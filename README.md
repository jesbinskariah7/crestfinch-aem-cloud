# Crestfinch Financial

Crestfinch Financial is an AEM as a Cloud Service reference implementation demonstrating a responsive, authorable financial-services website built with Adobe Experience Manager Core Components, editable templates, the Style System and a Webpack-based frontend.

The project demonstrates practical AEM development patterns, reusable component architecture, content management and local development workflows.

> **Disclaimer:** Crestfinch Financial is a fictional banking demonstration. It is not a real financial institution and does not offer, process or provide financial products or services.

## Website Preview

### Homepage

![Crestfinch Financial homepage](docs/screenshots/homepage-desktop.png)

### Product Page

![Savings Account product page](docs/screenshots/savings-account-desktop.png)

### Mobile Experience

<img src="docs/screenshots/homepage-mobile.png"
     alt="Crestfinch Financial responsive mobile homepage"
     width="300"/>

## Implemented Features

### Website Experience

- Responsive homepage with a hero, product cards and frequently asked questions.
- Dedicated Savings Account, Credit Card and Personal Loan pages.
- Reusable header and footer Experience Fragments.
- Responsive desktop navigation and mobile hamburger menu.
- Core Search component integration.
- Branded imagery and favicon.
- Accessible heading hierarchy, image alternative text and keyboard-operable accordions.

### AEM Development

- Project-specific proxies extending Adobe Core Components.
- Editable templates and reusable content policies.
- Style System-driven component variations.
- CSS-driven responsive product layouts.
- Digital Asset Management for brand and product imagery.
- Experience Fragment integration through page templates.
- Separate application and content packages using Apache Jackrabbit FileVault.

### Development Workflow

- Maven-based multi-module project architecture.
- Webpack-based frontend build and AEM client library generation.
- SCSS-based styling and responsive design.
- PowerShell utility for selective AEM content package exports.
- Source-controlled sample content, templates and policies.

## Technical Architecture

The project follows the Adobe AEM Maven multi-module architecture.

Adobe Core Components provide the foundation for project-specific component proxies, allowing existing AEM capabilities to be reused without unnecessary custom implementations.

Editable templates and content policies define the authoring experience. The AEM Style System provides reusable visual variations for homepage heroes, product cards, product sections and FAQ accordions.

Experience Fragments provide shared header and footer content, while DAM manages brand and product imagery.

The frontend uses SCSS, TypeScript and Webpack to generate AEM client libraries. Application code, OSGi configurations and sample content are packaged separately and assembled through the aggregate package.

## Technology Stack

| Technology | Purpose |
| --- | --- |
| AEM as a Cloud Service SDK | Local AEM development and authoring |
| Adobe Core Components | Reusable component foundation |
| HTL | Server-side component rendering |
| Java and Sling | AEM backend foundation |
| OSGi | Service and configuration architecture |
| Apache Jackrabbit FileVault | AEM content packaging |
| SCSS | Responsive styling |
| TypeScript and JavaScript | Frontend development |
| Webpack | Frontend build and client library generation |
| Maven | Build and package management |
| PowerShell | Development workflow automation |
| Git | Source control |

## Maven Modules

| Module | Responsibility |
| --- | --- |
| `all` | Aggregates application and content packages for installation. |
| `core` | Java OSGi bundle module and unit testing foundation. |
| `ui.apps` | AEM components, client libraries and application resources. |
| `ui.apps.structure` | FileVault repository structure definitions for application packages. |
| `ui.config` | OSGi configuration package. |
| `ui.content` | Sample site content, templates, policies, Experience Fragments and DAM assets. |
| `ui.frontend` | Webpack frontend build using SCSS and TypeScript. |
| `it.tests` | Integration testing module. |
| `ui.tests` | Cypress-based UI testing module. |
| `dispatcher` | Cloud-optimized Dispatcher configuration module. |

## Local Development

### Prerequisites

- Adobe AEM as a Cloud Service SDK.
- A compatible Java Development Kit.
- Apache Maven.
- Git.
- Node.js and npm for standalone frontend development.

The project targets the following AEM SDK API version configured in the root POM:

`2026.11.29643.20261114T000343Z-261000`

The AEM SDK must be obtained separately through authorised Adobe distribution channels.

### Configured Build Toolchain

| Tool | Project configuration |
| --- | --- |
| Cloud Manager Java | Java 21 |
| Maven Java requirement | Java 11 or newer |
| Java compiler release | 11 |
| Maven minimum version | 3.3.9 |
| Frontend Node.js | 16.17.0 |
| Frontend npm | 8.15.0 |

These values reflect the project build configuration. Use a JDK compatible with the selected AEM SDK.

### Build the Project

From the repository root:

```sh
mvn clean install
```

### Install on Local AEM Author

Start the local AEM Author instance on port `4502`, then run:

```sh
mvn clean install -PautoInstallSinglePackage
```

The Maven installation profile uses the Author connection settings defined in the root POM.

### Standalone Frontend Build

```sh
cd ui.frontend
npm ci
npm run prod
```

## Local Site URLs

Once the project is installed on a compatible local AEM Author instance, the following pages are available:

| Page | URL |
| --- | --- |
| Homepage | [Open homepage](http://localhost:4502/content/crestfinch/language-masters/en.html) |
| Savings Account | [Open Savings Account](http://localhost:4502/content/crestfinch/language-masters/en/savings-account.html) |
| Credit Card | [Open Credit Card](http://localhost:4502/content/crestfinch/language-masters/en/credit-card.html) |
| Personal Loan | [Open Personal Loan](http://localhost:4502/content/crestfinch/language-masters/en/personal-loan.html) |

These URLs require a running local AEM Author instance. They are not publicly hosted website addresses.

## Development Utilities

### AEM Content Export Utility

The repository includes a PowerShell-based utility designed to simplify selective content exports from a local AEM Author instance.

The utility supports:

- Exporting selected JCR repository paths.
- Creating local AEM content packages.
- Configuring package filter roots.
- Building and downloading content packages.
- Verifying package operation responses.
- Supporting a review-driven content synchronisation workflow.

Exported packages can be inspected before intended content changes are incorporated into the project source.

The utility does not automatically overwrite source files, install packages or commit changes.

- [Content export script](scripts/export-aem-content.ps1)
- [Development utilities guide](docs/crestfinch-development-utilities.md)

## Content Management

The sample website content, editable templates, policies, Experience Fragments and DAM assets are represented in the `ui.content` FileVault package.

Local authoring changes intended for the reference implementation follow a selective workflow:

1. Author and validate content in local AEM.
2. Export the required repository paths.
3. Inspect the downloaded package.
4. Incorporate the intended changes into source control.
5. Review Git differences and validate the Maven build.

This approach allows the sample website to evolve alongside its component and template implementation while maintaining reviewable source changes.

## Project Scope

This repository contains a content-driven AEM website reference implementation intended for local development and technical demonstration.

The implemented website does not perform real financial transactions or provide banking services.

Build, authoring and visual validation have been performed in a local AEM SDK environment. Production hosting, live financial integrations and Cloud Manager pipeline execution are not claimed as part of this implementation.

## License and Attribution

This project is based on the Adobe AEM Project Archetype and Adobe Core Components.

Refer to [LICENSE](LICENSE) for the repository license and retain applicable third-party copyright notices when redistributing the project.

Adobe and Adobe Experience Manager are trademarks of Adobe.

Crestfinch Financial is a fictional brand created for this technical demonstration.