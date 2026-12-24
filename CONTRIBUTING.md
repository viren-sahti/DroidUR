# Contributing to DroidUR

Thank you for your interest in contributing to DroidUR.

DroidUR (Droid User Repository) is an independent APT repository dedicated exclusively to Termux packages.

We welcome contributions from developers and the community.

## Package Requirements

Every submitted package must:

- Be specifically built for Termux.
- Target the aarch64 architecture.
- Use the Debian .deb package format.
- Follow Termux filesystem conventions.
- Include valid Debian package metadata.
- Declare all required dependencies.
- Be legally distributable.
- Not contain malicious code.
- Not conflict with existing Termux packages.

DroidUR does not accept Android APK files or ordinary Debian and Ubuntu packages.

## Architecture Support

| Architecture | Support |
|---|---|
| aarch64 | Supported |
| arm | Unsupported |
| armhf | Unsupported |
| x86_64 | Unsupported |
| i686 | Unsupported |

Only aarch64 packages are currently accepted.

## Package Naming

Package files must follow this naming convention:

package_version_aarch64.deb

Example:

example_1.0.0_aarch64.deb

The filename must match the package metadata.

## Repository Structure

All packages must be submitted to:

packages/main/

Do not create additional package directories or manually modify generated repository metadata.

## Package Validation

Before submitting a package, verify its metadata:

dpkg-deb --info example_1.0.0_aarch64.deb

Check its architecture:

dpkg-deb -f example_1.0.0_aarch64.deb Architecture

Check its package name:

dpkg-deb -f example_1.0.0_aarch64.deb Package

Check its version:

dpkg-deb -f example_1.0.0_aarch64.deb Version

The architecture must be:

aarch64

## Submission Process

All community package submissions must be made through GitHub Pull Requests.

### 1. Fork the Repository

Fork the official repository:

https://github.com/viren-sahti/DroidUR

### 2. Clone Your Fork

git clone https://github.com/YOUR_USERNAME/DroidUR.git
cd DroidUR

### 3. Create a Branch

git checkout -b add-example-package

### 4. Add Your Package

Place your validated package inside:

packages/main/

Example:

cp example_1.0.0_aarch64.deb packages/main/

### 5. Commit Your Changes

git add packages/main/example_1.0.0_aarch64.deb
git commit -m "Add example package"

### 6. Push Your Branch

git push origin add-example-package

### 7. Open a Pull Request

Open a Pull Request against the official DroidUR repository:

https://github.com/viren-sahti/DroidUR/compare

Include the following information:

- Package name.
- Package version.
- Package description.
- Original source code URL.
- Project license.
- Package dependencies.
- Confirmation that the package was tested on Termux aarch64.

## Required Submission Information

Every Pull Request must provide:

| Field | Description |
|---|---|
| Package name | Official Debian package name |
| Version | Submitted package version |
| Description | Short explanation of the package |
| Source | Original project or source repository |
| License | Software license |
| Architecture | aarch64 |
| Dependencies | Required Termux packages |
| Testing | Installation and functionality testing |

Incomplete submissions may be asked to provide additional information.

## Review Process

All submissions are subject to maintainer review.

The review process includes:

1. Package metadata validation.
2. Architecture verification.
3. Filename verification.
4. Dependency review.
5. Source and licensing review.
6. Security assessment.
7. Installation and functionality testing where possible.

GitHub Actions automatically validates submitted packages.

Passing automated checks does not guarantee acceptance.

Maintainers may request changes or reject packages that do not meet project requirements.

## Security Requirements

Contributors must not:

- Submit malicious or intentionally harmful packages.
- Include unauthorized proprietary software.
- Hide executable behavior.
- Include undocumented network activity.
- Distribute known malicious payloads.
- Attempt to compromise repository infrastructure.
- Modify publishing or signing infrastructure through package submissions.

Never submit private signing keys, GitHub tokens, credentials or other secrets.

Repository signing keys are managed exclusively by DroidUR maintainers.

## Package Updates

Updates to existing packages must be submitted through Pull Requests.

When updating a package:

- Increment its version.
- Preserve the correct package name.
- Maintain Termux compatibility.
- Verify dependencies.
- Test the updated package.
- Include updated source and licensing information when applicable.

## Package Removal

Package removal is handled exclusively by DroidUR maintainers.

Contributors must not directly remove existing packages without maintainer approval.

## Licensing

Contributors are responsible for ensuring that their packages and included software comply with their respective licenses.

Provide the original source code URL and license information with every submission.

## Maintainers

DroidUR is maintained by its project owner and authorized contributors.

Official repository:

https://github.com/viren-sahti/DroidUR

## Thank You

Every valid contribution helps expand the DroidUR package ecosystem.

Thank you for contributing to DroidUR.
