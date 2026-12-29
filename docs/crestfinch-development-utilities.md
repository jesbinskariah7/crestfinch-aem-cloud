# Crestfinch Financial — Development utilities

## Automated AEM content export

**Status:** Verified on the local AEM as a Cloud Service SDK (29 December 2026).
**Utility:** `scripts/export-aem-content.ps1` (Windows PowerShell 5.1+).
**Scope:** Local Author only, `http://localhost:4502`. No additional paid tools.

### Purpose

Automate repetitive Package Manager operations when exporting authored demo content, Experience Fragments, editable templates, content policies and DAM assets for inspection and source synchronisation. This is separate from Maven-based application packaging and production content publishing.

### Implementation

The PowerShell utility uses the following Package Manager HTTP operations:

| Operation | Endpoint |
| --- | --- |
| Create | `POST /crx/packmgr/service/.json/etc/packages/crestfinch/<name>.zip?cmd=create` |
| Configure filter roots | `POST /crx/packmgr/update.jsp` |
| Build | `POST /crx/packmgr/service/.json/etc/packages/crestfinch/<name>.zip?cmd=build` |
| Download | `GET /etc/packages/crestfinch/<name>.zip` |
| Verify | Read `META-INF/vault/filter.xml` in the ZIP with .NET ZipArchive; compare with requested roots |

Package listing was separately validated with `GET /crx/packmgr/service.jsp?cmd=ls`. The create/update responses supply the actual JCR package path, which is checked against the requested name and group.

The script prompts for the local password using `Read-Host -AsSecureString`. It constructs a Basic authentication header in process memory and passes the header to curl through its standard input configuration, not a committed file or command-line password. Use this local HTTP setup only for the loopback SDK; Base64 is not encryption. Do not expose the local AEM instance or hardcode credentials.

The utility accepts an array of explicit JCR filter roots, limits paths to Crestfinch project subtrees, rejects overly broad or malformed paths, downloads to the Windows Downloads folder, and uses the exact provided package name. The downloaded ZIP is staged and its FileVault filters checked before it is moved to its final filename. It does not extract the ZIP, install packages, modify Maven source files or commit changes. Verify the source diff separately.

### Usage

From the project root in VS Code PowerShell, with local Author running:

```powershell
.\scripts\export-aem-content.ps1 `
    -PackageName "branding-multi-root-test" `
    -Roots @(
        "/content/experience-fragments/crestfinch/language-masters/en/site/header/master",
        "/content/crestfinch/language-masters/en/jcr:content",
        "/content/dam/crestfinch/brand"
    )
```

Output: `%USERPROFILE%\Downloads\branding-multi-root-test.zip`.

This three-root export was successfully validated by the project owner. The filter on the homepage's `jcr:content` intentionally excludes child product pages.

The script also provides an explicit `-Refresh` switch to reuse a named existing AEM package, replace its filters, rebuild and replace the local ZIP after verification. This mode is implemented but **not yet confirmed through an end-to-end local test**. Without the switch, existing downloads are rejected and the AEM API will reject a duplicate package name. Package names are not automatically given timestamps.

### Engineering value and real-world applicability

- **Efficiency:** One command replaces manual package creation, root selection, building and downloading.
- **Repeatability:** Explicit JCR paths and verified filter definitions make exports predictable.
- **Separation of concerns:** FileVault exports are for authored content; Maven/FileVault builds application artefacts; Cloud Manager deploys application code in AEMaaCS.
- **Safety:** Scope-limited export, credential hygiene, no implicit installation and no automatic Git writes.
- **Troubleshooting:** Inspect API success messages and the actual returned package path instead of relying on HTTP status alone. A package creation request can return HTTP 200 with an unsuccessful application-level response, for example when the name already exists.
- **Portability:** Validate endpoint compatibility on each authorised SDK/environment. The Package Manager update endpoint is implementation-specific and can change; this script is not presented as a production Cloud Service content-management API.

For a real AEM project, this pattern can help with controlled development content exports and migration preparation. Production migrations must follow the organisation's permissions, security, content governance and supported Cloud Service migration processes. Do not routinely package sensitive enterprise content into a public source repository.

### Interview explanation

> I automated local AEM content exports with PowerShell and the Package Manager HTTP endpoints. The script creates a narrow FileVault package, configures multiple JCR roots, builds and downloads it, and verifies the filter XML directly inside the archive. This reduces manual work and allows reproducible development fixtures while keeping content export separate from code deployment. I deliberately kept credentials out of source control and made destructive or replacement behaviour explicit. For Cloud Service, I would assess supported interfaces and access controls before adopting the same approach beyond the local SDK.

### Evidence and references

- Verified individually: list, create, configure filters, build, download, ZIP inspection.
- Verified consolidated script: single-root header test; download-only test; final multi-root branding export.
- Pending: repeat export with the explicit `-Refresh` switch; selective source synchronisation and deployment from a clean environment.
- [Adobe Package Manager — AEM as a Cloud Service](https://experienceleague.adobe.com/en/docs/experience-manager-cloud-service/content/implementing/developer-tools/package-manager)
- [Adobe cURL operations — AEM 6.5 (historical API reference; tested locally)](https://experienceleague.adobe.com/en/docs/experience-manager-65/content/sites/administering/operations/curl)
- [Adobe knowledge-base note on Cloud Service package endpoint compatibility](https://experienceleague.adobe.com/en/docs/experience-cloud-kcs/kbarticles/ka-24225)
- [Experience League Community: update.jsp filter configuration](https://experienceleaguecommunities.adobe.com/adobe-experience-manager-sites-8/updating-an-existing-package-through-curl-42099)

This section is also intended for the final Crestfinch learning/interview PDF under tooling, FileVault and local development automation.
