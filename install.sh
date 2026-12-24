#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

VERSION="0.1.0"
REPO_NAME="DroidUR"
REPO_URL="https://viren-sahti.github.io/DroidUR"
KEY_URL="$REPO_URL/droidur-keyring.gpg"
EXPECTED_FINGERPRINT="REPLACE_WITH_YOUR_GPG_FINGERPRINT"
KEYRING="$PREFIX/etc/apt/keyrings/droidur.gpg"
SOURCE="$PREFIX/etc/apt/sources.list.d/droidur.list"
TMP_DIR=""
LOG_FILE=""
GREEN='\033[0;32m'
CYAN='\033[0;36m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
RESET='\033[0m'

if [[ ! -t 1 ]]; then
    GREEN='' CYAN='' BLUE='' RED='' YELLOW='' WHITE='' GRAY='' RESET=''
fi

cleanup() {
    if [[ -n "${TMP_DIR:-}" && -d "$TMP_DIR" ]]; then
        rm -rf "$TMP_DIR"
    fi
}

trap cleanup EXIT

line() {
    printf '%b\n' "${GRAY}────────────────────────────────────────${RESET}"
}

success() {
    printf '  %b✓%b %s\n' "$GREEN" "$RESET" "$1"
}

info() {
    printf '  %b●%b %s\n' "$CYAN" "$RESET" "$1"
}

warning() {
    printf '  %b!%b %s\n' "$YELLOW" "$RESET" "$1"
}

error() {
    printf '\n  %b✗ ERROR:%b %s\n\n' "$RED" "$RESET" "$1"
    exit 1
}

banner() {
    printf '\033[2J\033[H'
    printf '%b' "$CYAN"
    printf '  ██████╗ ██████╗  ██████╗ ██╗██████╗ ██╗   ██╗██████╗\n'
    printf '  ██╔══██╗██╔══██╗██╔═══██╗██║██╔══██╗██║   ██║██╔══██╗\n'
    printf '  ██║  ██║██████╔╝██║   ██║██║██║  ██║██║   ██║██████╔╝\n'
    printf '  ██║  ██║██╔══██╗██║   ██║██║██║  ██║██║   ██║██╔══██╗\n'
    printf '  ██████╔╝██║  ██║╚██████╔╝██║██║  ██║╚██████╔╝██║  ██║\n'
    printf '  ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ ╚═╝╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝\n'
    printf '%b' "$RESET"
    printf '\n'
    printf '  %bDroid User Repository%b\n' "$WHITE" "$RESET"
    printf '  %bInstaller v%s%b\n' "$GRAY" "$VERSION" "$RESET"
    printf '\n'
}

progress() {
    local current="$1"
    local total="$2"
    local width=30
    local filled=$((current * width / total))
    local empty=$((width - filled))

    printf '\r  %b[' "$CYAN"
    printf '%*s' "$filled" '' | tr ' ' '█'
    printf '%*s' "$empty" '' | tr ' ' '░'
    printf ']%b %3d%%' "$RESET" "$((current * 100 / total))"
    if (( current == total )); then
        printf '\n'
    fi
}

spinner_task() {
    local message="$1"
    shift
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local pid
    local frame=0

    "$@" >"$LOG_FILE" 2>&1 &
    pid=$!

    while kill -0 "$pid" 2>/dev/null; do
        printf '\r  %b%s%b %s' "$CYAN" "${frames[$frame]}" "$RESET" "$message"
        frame=$(((frame + 1) % ${#frames[@]}))
        sleep 0.1
    done

    if wait "$pid"; then
        printf '\r  %b✓%b %s\n' "$GREEN" "$RESET" "$message"
    else
        local status=$?
        printf '\r  %b✗%b %s\n' "$RED" "$RESET" "$message"
        printf '\n'
        tail -n 15 "$LOG_FILE" 2>/dev/null || true
        return "$status"
    fi
}

check_environment() {
    [[ -n "${PREFIX:-}" ]] || error "This installer must run inside Termux."

    case "$PREFIX" in
        /data/data/com.termux/files/usr|/data/user/0/com.termux/files/usr)
            ;;
        *)
            error "Unsupported environment. Please use the official Termux app."
            ;;
    esac

    command -v pkg >/dev/null 2>&1 || error "Termux package manager was not found."
    command -v apt >/dev/null 2>&1 || error "APT was not found."

    local arch
    arch="$(dpkg --print-architecture)"

    [[ "$arch" == "aarch64" ]] || error "Unsupported architecture: $arch. DroidUR only supports aarch64."

    success "Termux environment detected"
    success "Architecture: aarch64"
}

show_menu() {
    printf '\n'
    line
    printf '  %b1.%b Install / Update DroidUR\n' "$WHITE" "$RESET"
    printf '  %b2.%b Remove DroidUR\n' "$WHITE" "$RESET"
    printf '  %b3.%b Exit\n' "$WHITE" "$RESET"
    line
    printf '\n  Select an option [1-3]: '
    read -r choice

    case "$choice" in
        1) install_repository ;;
        2) remove_repository ;;
        3) printf '\n  Goodbye!\n\n'; exit 0 ;;
        *) error "Invalid selection." ;;
    esac
}

remove_repository() {
    banner
    printf '  %bRemove DroidUR%b\n\n' "$WHITE" "$RESET"

    if [[ ! -f "$SOURCE" && ! -f "$KEYRING" ]]; then
        info "DroidUR is not installed."
        exit 0
    fi

    printf '  This removes the DroidUR APT source and public key.\n'
    printf '  Installed packages will not be removed.\n\n'
    printf '  Continue? [y/N]: '
    read -r answer

    case "$answer" in
        y|Y|yes|YES) ;;
        *) printf '\n  Cancelled.\n\n'; exit 0 ;;
    esac

    rm -f "$SOURCE" "$KEYRING"

    if apt update >"$LOG_FILE" 2>&1; then
        success "APT package lists refreshed"
    else
        warning "Other configured repositories reported an error."
    fi

    success "DroidUR repository removed"
    printf '\n  %bDroidUR has been removed.%b\n\n' "$GREEN" "$RESET"
}

rollback() {
    if [[ "${CHANGES_STARTED:-0}" -ne 1 ]]; then
        return
    fi

    warning "Restoring previous repository configuration..."

    if [[ "${HAD_KEY:-0}" -eq 1 ]]; then
        cp "$TMP_DIR/old-key" "$KEYRING"
    else
        rm -f "$KEYRING"
    fi

    if [[ "${HAD_SOURCE:-0}" -eq 1 ]]; then
        cp "$TMP_DIR/old-source" "$SOURCE"
    else
        rm -f "$SOURCE"
    fi
}

install_repository() {
    banner

    printf '  %bInstalling DroidUR%b\n\n' "$WHITE" "$RESET"

    TMP_DIR="$(mktemp -d)"
    LOG_FILE="$TMP_DIR/install.log"

    check_environment

    progress 1 6

    if ! command -v gpg >/dev/null 2>&1; then
        spinner_task "Installing GPG dependencies" pkg install -y gnupg || error "Could not install GPG."
    else
        success "GPG is available"
    fi

    command -v curl >/dev/null 2>&1 || error "curl is missing. Run: pkg install curl"

    progress 2 6

    [[ "$EXPECTED_FINGERPRINT" =~ ^[A-Fa-f0-9]{40}$ ]] || error "The installer has not been configured with the DroidUR signing fingerprint."

    spinner_task "Checking repository availability" \
        curl -fsSL --retry 3 --connect-timeout 15 \
        "$REPO_URL/dists/termux/InRelease" \
        -o "$TMP_DIR/InRelease" || error "The repository is not published yet."

    progress 3 6

    spinner_task "Downloading DroidUR public key" \
        curl -fsSL --retry 3 --connect-timeout 15 \
        "$KEY_URL" -o "$TMP_DIR/droidur.gpg" || error "Could not download the public key."

    [[ -s "$TMP_DIR/droidur.gpg" ]] || error "Downloaded public key is empty."

    local actual_fingerprint
    actual_fingerprint="$(gpg --batch --show-keys --with-colons "$TMP_DIR/droidur.gpg" | awk -F: '$1 == "fpr" { print toupper($10); exit }')"

    [[ "$actual_fingerprint" == "${EXPECTED_FINGERPRINT^^}" ]] || error "GPG fingerprint verification failed. Do not install this repository."

    success "GPG signing key verified"

    progress 4 6

    mkdir -p "$PREFIX/etc/apt/keyrings"
    mkdir -p "$PREFIX/etc/apt/sources.list.d"

    HAD_KEY=0
    HAD_SOURCE=0

    if [[ -f "$KEYRING" ]]; then
        HAD_KEY=1
        cp "$KEYRING" "$TMP_DIR/old-key"
    fi

    if [[ -f "$SOURCE" ]]; then
        HAD_SOURCE=1
        cp "$SOURCE" "$TMP_DIR/old-source"
    fi

    printf 'deb [arch=aarch64 signed-by=%s] %s termux main\n' \
        "$KEYRING" "$REPO_URL" > "$TMP_DIR/droidur.list"

    CHANGES_STARTED=1

    cp "$TMP_DIR/droidur.gpg" "$KEYRING"
    chmod 644 "$KEYRING"

    cp "$TMP_DIR/droidur.list" "$SOURCE"
    chmod 644 "$SOURCE"

    success "APT source configured"
    progress 5 6

    if ! spinner_task "Updating APT package lists" apt update; then
        rollback
        CHANGES_STARTED=0
        error "APT update failed. Previous configuration was restored."
    fi

    progress 6 6

    CHANGES_STARTED=0

    printf '\n'
    line
    printf '  %b✓ DroidUR installed successfully!%b\n' "$GREEN" "$RESET"
    line
    printf '\n'
    printf '  %bRepository:%b %s\n' "$WHITE" "$RESET" "$REPO_URL"
    printf '  %bArchitecture:%b aarch64\n' "$WHITE" "$RESET"
    printf '  %bInstaller:%b v%s\n' "$WHITE" "$RESET" "$VERSION"
    printf '\n'
    printf '  You can now install packages using:\n\n'
    printf '  %bapt search PACKAGE_NAME%b\n' "$CYAN" "$RESET"
    printf '  %bapt install PACKAGE_NAME%b\n' "$CYAN" "$RESET"
    printf '\n'
    line
    printf '\n'
}

main() {
    banner
    check_environment
    show_menu
}

main
