# DroidUR

**Droid User Repository** is an independent APT repository dedicated exclusively to Termux packages.

## Project Configuration

| Property | Value |
|---|---|
| Name | DroidUR |
| Full Name | Droid User Repository |
| Platform | Termux |
| Architecture | aarch64 |
| Package Format | `.deb` |
| Package Manager | APT |
| Distribution | `termux` |
| Component | `main` |
| Repository Signing | GPG |
| Hosting | GitHub Pages |
| Automation | GitHub Actions |

## Repository

**Repository URL**

``````text
https://viren-sahti.github.io/DroidUR/
``````

**GitHub Source**

``````text
https://github.com/viren-sahti/DroidUR
``````

## Installation

### 1. Add the signing key

``````bash
mkdir -p "$PREFIX/etc/apt/keyrings"

curl -fsSL \
https://viren-sahti.github.io/DroidUR/droidur-keyring.gpg \
-o "$PREFIX/etc/apt/keyrings/droidur.gpg"

chmod 644 "$PREFIX/etc/apt/keyrings/droidur.gpg"
``````

### 2. Add the repository

``````bash
printf 'deb [arch=aarch64 signed-by=%s/etc/apt/keyrings/droidur.gpg] https://viren-sahti.github.io/DroidUR termux main\n' "$PREFIX" \
> "$PREFIX/etc/apt/sources.list.d/droidur.list"
``````

### 3. Update package indexes

``````bash
apt update
``````

### 4. Install packages

``````bash
apt install package-name
``````

## Repository Structure

``````text
DroidUR/
├── .github/
│ └── workflows/
│ ├── publish.yml
│ └── validate.yml
├── packages/
│ └── main/
├── scripts/
│ └── build-repo.sh
├── droidur-keyring.gpg
├── droidur-public-key.asc
├── index.html
├── README.md
└── .gitignore
``````

## Package Requirements

All packages submitted to DroidUR must:

- Be specifically built for Termux.
- Target the `aarch64` architecture.
- Use the Debian `.deb` package format.
- Follow Termux filesystem and dependency conventions.
- Have valid package metadata.
- Follow the filename format:

``````text
package_version_aarch64.deb
``````

Packages must be placed inside:

``````text
packages/main/
``````

DroidUR does not distribute Android APKs or ordinary Debian/Ubuntu desktop packages.

## Automated Publishing

DroidUR uses GitHub Actions to automate repository maintenance and publishing.

The publishing workflow:

1. Validates submitted packages.
2. Checks package architecture and filenames.
3. Generates APT package indexes.
4. Generates repository release metadata.
5. Signs repository metadata using GPG.
6. Publishes the repository to GitHub Pages.

The validation workflow checks package metadata and shell scripts.

## Repository Security

DroidUR uses GPG signatures to protect repository metadata and allow APT clients to verify its authenticity.

The repository distributes its public signing key through:

``````text
droidur-keyring.gpg
droidur-public-key.asc
``````

The private signing key is stored securely in GitHub Actions Secrets and must never be committed to the repository.

## Architecture Support

DroidUR currently supports:

``````text
aarch64
``````

Additional architectures are not currently supported.

## License

See [LICENSE](LICENSE) for licensing information.
