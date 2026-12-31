#Requires -Version 5.1
<#
.SYNOPSIS
Exports selected Crestfinch demo content from the local AEM Author SDK.

.DESCRIPTION
Creates a content package with the exact supplied name, sets its filters,
builds it, downloads it to the Windows Downloads folder and verifies its
filters directly inside the ZIP. Does not extract files, install packages
or commit changes. Existing packages/downloads are not overwritten by
default. With -Refresh, the named existing AEM package's filters are replaced,
it is rebuilt, and the local ZIP is replaced only after filter verification.
The generated package remains in the local AEM Package Manager.

.EXAMPLE
.\scripts\export-aem-content.ps1 -PackageName "branding" -Roots @(
    "/content/experience-fragments/crestfinch/language-masters/en/site/header/master",
    "/content/crestfinch/language-masters/en/jcr:content",
    "/content/dam/crestfinch/brand"
)
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9_-]{0,59}$')]
    [string] $PackageName,

    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string[]] $Roots,

    [ValidateNotNullOrEmpty()]
    [string] $Username = "admin",

    [switch] $Refresh
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$baseUrl = "http://localhost:4502"
$group = "crestfinch"
$allowedRoots = @(
    "/content/crestfinch",
    "/content/dam/crestfinch",
    "/content/experience-fragments/crestfinch",
    "/conf/crestfinch"
)

# Guard against accidental exports outside the fictional showcase.
foreach ($root in $Roots) {
    $allowed = $false
    foreach ($prefix in $allowedRoots) {
        if ($root.StartsWith("$prefix/", [System.StringComparison]::Ordinal)) {
            $allowed = $true
        }
    }
    if (-not $allowed -or $root -match '(^|/)\.{1,2}(/|$)|//|[?#%\\\x00-\x1F]' -or $root.EndsWith("/")) {
        throw "Invalid or overly broad Crestfinch export path: $root"
    }
}

$Roots = @($Roots | Sort-Object -Unique -CaseSensitive)
Get-Command curl.exe -ErrorAction Stop | Out-Null

$runName = $PackageName
if ($runName -match '^(CON|PRN|AUX|NUL|COM[0-9]|LPT[0-9])$') {
    throw "Package name is a reserved Windows filename: $runName"
}

$downloads = Join-Path $env:USERPROFILE "Downloads"
if (-not (Test-Path -LiteralPath $downloads -PathType Container)) {
    throw "Downloads folder not found: $downloads"
}

$zip = Join-Path $downloads "$runName.zip"
if (Test-Path -LiteralPath $zip) {
    if (-not (Test-Path -LiteralPath $zip -PathType Leaf)) {
        throw "Download destination is not a file: $zip"
    }
    if (-not $Refresh) {
        throw "An export with this name already exists in Downloads. Use -Refresh to rebuild and replace it intentionally, or choose another package name."
    }
}
# Stage the download alongside the destination so a verified ZIP can be
# moved/replaced on the same volume without touching the previous ZIP first.
$stagedZip = Join-Path $downloads ".$runName-$([guid]::NewGuid()).download"

$exportDir = Join-Path $env:TEMP "crestfinch-export-$([guid]::NewGuid())"
New-Item -ItemType Directory -Path $exportDir | Out-Null
$filterFile = Join-Path $exportDir "filters.json"

$filters = @($Roots | ForEach-Object { @{ root = $_; rules = @() } })
$json = ConvertTo-Json -InputObject $filters -Depth 5 -Compress
[System.IO.File]::WriteAllText($filterFile, $json, [System.Text.UTF8Encoding]::new($false))

Write-Host "Local export: $runName"
Write-Host "Download destination: $zip"
Write-Host "Requested filter roots:"
$Roots | ForEach-Object { Write-Host "  $_" }

# Prompt once. Send the Basic header via curl's stdin configuration rather
# than putting a password/token in command arguments or a config file.
$securePassword = Read-Host "Enter the local AEM password for $Username" -AsSecureString
try {
    $credential = [System.Net.NetworkCredential]::new($Username, $securePassword)
    $token = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("${Username}:$($credential.Password)"))
    $authConfig = 'header = "Authorization: Basic ' + $token + '"'
    $credential = $null
    $token = $null

    function Invoke-AemCurl {
        param([string[]] $CurlArguments, [string] $Operation)

        $response = $authConfig | & curl.exe --disable --config - --fail --silent --show-error --connect-timeout 15 --max-time 600 @CurlArguments
        if ($LASTEXITCODE -ne 0) {
            throw "$Operation failed (curl exit code $LASTEXITCODE)."
        }
        return $response
    }

    function Assert-AemSuccess {
        param([object] $Response, [string] $Operation)

        $result = ($Response -join "`n") | ConvertFrom-Json
        if ($result.success -ne $true) {
            $message = $result.PSObject.Properties["msg"]
            $detail = if ($message) { [string] $message.Value } else { "No message returned." }
            throw "${Operation} was not confirmed successful by AEM: $detail"
        }
        return $result
    }

    function Assert-PackagePath {
        param([string] $Path)

        # Only accept the exact package name and group we requested.
        $expected = "/etc/packages/$group/$runName.zip"
        if ($Path -cne $expected) {
            throw "Unexpected AEM package path: $Path. Expected: $expected"
        }
    }

    if ($Refresh) {
        Write-Host "[1/5] Refreshing existing package..."
        $packagePath = "/etc/packages/$group/$runName.zip"
        Write-Host "Refresh requested: existing package filters will be replaced."
        Assert-PackagePath $packagePath
    }
    else {
        Write-Host "[1/5] Creating package..."
        $create = Invoke-AemCurl -Operation "Create package" -CurlArguments @(
            "--request", "POST",
            "--data-urlencode", "packageName=$runName",
            "--data-urlencode", "groupName=$group",
            "$baseUrl/crx/packmgr/service/.json/etc/packages/$group/${runName}.zip?cmd=create"
        )
        $created = Assert-AemSuccess $create "Create package"
        $packagePath = [string] $created.path
        Assert-PackagePath $packagePath
    }

    Write-Host "[2/5] Setting filters..."
    $update = Invoke-AemCurl -Operation "Update filters" -CurlArguments @(
        "--form", "path=$packagePath",
        "--form", "packageName=$runName",
        "--form", "groupName=$group",
        "--form", "filter=<$filterFile",
        "--form", "_charset_=UTF-8",
        "$baseUrl/crx/packmgr/update.jsp"
    )
    $updated = Assert-AemSuccess $update "Update filters"
    $packagePath = [string] $updated.path
    Assert-PackagePath $packagePath

    Write-Host "[3/5] Building package..."
    $build = Invoke-AemCurl -Operation "Build package" -CurlArguments @(
        "--request", "POST",
        "$baseUrl/crx/packmgr/service/.json${packagePath}?cmd=build"
    )
    $null = Assert-AemSuccess $build "Build package"

    Write-Host "[4/5] Downloading package..."
    $null = Invoke-AemCurl -Operation "Download package" -CurlArguments @(
        "--output", $stagedZip,
        "$baseUrl$packagePath"
    )
    if (-not (Test-Path -LiteralPath $stagedZip -PathType Leaf)) {
        throw "Downloaded ZIP not found."
    }

    Write-Host "[5/5] Verifying filter definitions inside ZIP..."
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [System.IO.Compression.ZipFile]::OpenRead($stagedZip)
    try {
        $entry = $archive.GetEntry("META-INF/vault/filter.xml")
        if ($null -eq $entry) {
            throw "FileVault filter.xml is missing from the ZIP."
        }
        $reader = [System.IO.StreamReader]::new($entry.Open())
        try {
            [xml] $actual = $reader.ReadToEnd()
        }
        finally {
            $reader.Dispose()
        }
    }
    finally {
        $archive.Dispose()
    }
    $actualRoots = @($actual.SelectNodes("/workspaceFilter/filter") | ForEach-Object { $_.GetAttribute("root") })
    if ($actualRoots.Count -ne $Roots.Count -or
        @($actual.SelectNodes("/workspaceFilter/filter/*")).Count -ne 0 -or
        @(Compare-Object -ReferenceObject $Roots -DifferenceObject $actualRoots -CaseSensitive).Count -ne 0) {
        throw "Export filter verification failed. Do not use this export for source synchronisation."
    }

    if (Test-Path -LiteralPath $zip) {
        if (-not $Refresh) {
            throw "Download destination already exists. The existing ZIP has not been overwritten."
        }
        [System.IO.File]::Replace($stagedZip, $zip, [NullString]::Value)
    }
    else {
        [System.IO.File]::Move($stagedZip, $zip)
    }

    Write-Host "Export and filter verification successful."
    [pscustomobject] @{
        PackagePath = $packagePath
        ZipFile = $zip
        FiltersVerified = $true
    }
}
finally {
    $authConfig = $null
    $token = $null
    $credential = $null
    $securePassword.Dispose()
    Remove-Item -LiteralPath $stagedZip -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $filterFile -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $exportDir -ErrorAction SilentlyContinue
}
