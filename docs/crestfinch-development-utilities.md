# Crestfinch Financial — Development utilities

## AEM content export utility

- **Utility:** [`scripts/export-aem-content.ps1`](../scripts/export-aem-content.ps1)
- **Platform:** Windows PowerShell 5.1 or later.
- **Scope:** Local AEM Author at `http://localhost:4502`.

### Purpose

The script automates selected AEM Package Manager operations for exporting authored demonstration content, Experience Fragments, editable templates, content policies and DAM assets. It creates a FileVault package, applies explicit JCR filter roots, builds and downloads the package, then verifies the filter definitions in the ZIP. This export is separate from Maven application packaging.

### Prerequisites and authentication

- A running local AEM Author instance reachable at `http://localhost:4502`.
- An account authorised to create and update packages on that local instance.
- Windows PowerShell 5.1+, `curl.exe` and the .NET ZIP support used by PowerShell.

The script prompts for the account password using `Read-Host -AsSecureString`. It constructs a Basic authentication header in process memory and passes it to `curl.exe` through standard input, not as a command-line password or committed file. The connection uses HTTP and is intended for loopback local development only: Base64 is not encryption. Do not expose the local AEM instance, hardcode credentials or use this script against a production environment.

### Supported parameters

| Parameter | Requirement and behavior |
| --- | --- |
| `-PackageName` | Required. Exact package name; 1–60 characters, starting with a letter or digit and containing only letters, digits, underscores or hyphens. The package group is fixed to `crestfinch`. |
| `-Roots` | Required array of explicit JCR roots. Roots must be descendants of `/content/crestfinch`, `/content/dam/crestfinch`, `/content/experience-fragments/crestfinch` or `/conf/crestfinch`. Broad roots and malformed paths are rejected; duplicate roots are removed. |
| `-Username` | Optional. Change it if the local Author account differs from the script's default local account. |
| `-Refresh` | Optional switch. Explicitly reuses the named AEM package, replaces its filters and rebuilds it. If a same-named ZIP already exists locally, it is replaced only after the downloaded ZIP passes filter verification. |

Without `-Refresh`, an existing local ZIP is rejected and a duplicate AEM package is expected to fail at package creation. Names are not automatically timestamped; choose a distinct package name for a new export.

### Example

Run from the repository root with local Author available:

```powershell
.\scripts\export-aem-content.ps1 `
    -PackageName "brand-content-export" `
    -Roots @(
        "/content/experience-fragments/crestfinch/language-masters/en/site/header/master",
        "/content/crestfinch/language-masters/en/jcr:content",
        "/content/dam/crestfinch/brand"
    )
```

The ZIP is downloaded to `%USERPROFILE%\Downloads\brand-content-export.zip`. The homepage `jcr:content` root intentionally excludes child pages.

### Package workflow and verification

The utility creates a package, configures filters through AEM's Package Manager update endpoint, builds the package, downloads the ZIP to a staging file and inspects `META-INF/vault/filter.xml`. It requires successful AEM JSON responses and checks that the returned package path matches the requested package name and group. It also checks the downloaded archive's filter roots against the requested roots and rejects nested filter rules.

HTTP success alone is not treated as package-operation success: the script checks the response's application-level `success` value and reports the returned error message when available. `curl.exe` uses failure reporting, connection and operation timeouts; a failed operation stops the workflow. A missing archive, unreadable ZIP or mismatched filter definition is rejected, and an unverified staged download is not moved to the final filename.

Package listing was separately checked through the Package Manager service. The consolidated script has been verified for package creation, filter configuration, build, download and ZIP filter inspection on a local AEM SDK. The explicit `-Refresh` path has not been confirmed by an end-to-end test.

### Safety and limitations

- Export roots are limited to the Crestfinch project subtrees; broad or malformed paths are rejected.
- The script does not extract the ZIP, install AEM packages, modify Maven source files or commit changes.
- `-Refresh` intentionally changes the filters and rebuilds the named package in local AEM. Use it only when that replacement is intended.
- The Package Manager update endpoint is implementation-specific. Verify compatibility for an authorised local SDK; this utility is not a production Cloud Service content-management interface.
- Do not export sensitive content into a public repository.

### Selective source synchronisation

For authored changes that should be represented in source:

1. Export only the required roots and verify the downloaded package and filter file.
2. Review the package contents and manually curate the intended changes into the corresponding `ui.content` source.
3. Inspect the source diff and validate the resulting package before using it.

The export script itself does not extract content or synchronise repository files. Selective source synchronisation from a clean environment has not been verified end to end; review every source change manually.

### Reference

- [Adobe Package Manager for AEM as a Cloud Service](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/implementing/developer-tools/package-manager)
