#!/bin/sh
# RobotDomainSearch CLI Installer
# Usage: curl -sSL https://raw.githubusercontent.com/erickuhn19/rds-skills/main/scripts/install.sh | sh
#
# Installs the latest `rds` binary for your platform.
# Supports: macOS (Intel/Apple Silicon), Linux (x86_64/arm64)

set -e

REPO="robotdomainsearch/releases"
BINARY="rds"
INSTALL_DIR="${RDS_INSTALL_DIR:-/usr/local/bin}"

# Colors (only if terminal supports it)
if [ -t 1 ]; then
  GREEN='\033[0;32m'
  YELLOW='\033[1;33m'
  RED='\033[0;31m'
  DIM='\033[0;90m'
  BOLD='\033[1m'
  NC='\033[0m'
else
  GREEN='' YELLOW='' RED='' DIM='' BOLD='' NC=''
fi

info()  { printf "${GREEN}▸${NC} %s\n" "$1"; }
warn()  { printf "${YELLOW}▸${NC} %s\n" "$1"; }
error() { printf "${RED}✗${NC} %s\n" "$1" >&2; exit 1; }

# Detect OS
detect_os() {
  case "$(uname -s)" in
    Darwin) echo "darwin" ;;
    Linux)  echo "linux" ;;
    *)      error "Unsupported OS: $(uname -s). RDS supports macOS and Linux." ;;
  esac
}

# Detect architecture
detect_arch() {
  case "$(uname -m)" in
    x86_64)  echo "amd64" ;;
    amd64)   echo "amd64" ;;
    aarch64) echo "arm64" ;;
    arm64)   echo "arm64" ;;
    *)       error "Unsupported architecture: $(uname -m). RDS supports amd64 and arm64." ;;
  esac
}

# Get latest version from GitHub API
get_latest_version() {
  if command -v curl > /dev/null 2>&1; then
    curl -sSL "https://api.github.com/repos/${REPO}/releases/latest" | grep '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/'
  elif command -v wget > /dev/null 2>&1; then
    wget -qO- "https://api.github.com/repos/${REPO}/releases/latest" | grep '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/'
  else
    error "Neither curl nor wget found. Please install one of them."
  fi
}

# Download file
download() {
  url="$1"
  dest="$2"
  if command -v curl > /dev/null 2>&1; then
    curl -sSL "$url" -o "$dest"
  elif command -v wget > /dev/null 2>&1; then
    wget -q "$url" -O "$dest"
  fi
}

main() {
  printf "\n${BOLD}RobotDomainSearch CLI Installer${NC}\n\n"

  OS=$(detect_os)
  ARCH=$(detect_arch)
  info "Detected platform: ${OS}/${ARCH}"

  # Get latest version
  info "Fetching latest release..."
  VERSION=$(get_latest_version)
  if [ -z "$VERSION" ]; then
    error "Could not determine latest version. Check https://github.com/${REPO}/releases"
  fi
  info "Latest version: ${VERSION}"

  # Build download URL
  ARCHIVE="${BINARY}_${OS}_${ARCH}.tar.gz"
  URL="https://github.com/${REPO}/releases/download/${VERSION}/${ARCHIVE}"
  CHECKSUM_URL="https://github.com/${REPO}/releases/download/${VERSION}/checksums.txt"

  # Create temp directory
  TMP_DIR=$(mktemp -d)
  trap 'rm -rf "$TMP_DIR"' EXIT

  # Download archive
  info "Downloading ${ARCHIVE}..."
  download "$URL" "${TMP_DIR}/${ARCHIVE}"

  # Download and verify checksum
  info "Verifying checksum..."
  download "$CHECKSUM_URL" "${TMP_DIR}/checksums.txt"

  EXPECTED=$(grep "${ARCHIVE}" "${TMP_DIR}/checksums.txt" | awk '{print $1}')
  if [ -n "$EXPECTED" ]; then
    if command -v sha256sum > /dev/null 2>&1; then
      ACTUAL=$(sha256sum "${TMP_DIR}/${ARCHIVE}" | awk '{print $1}')
    elif command -v shasum > /dev/null 2>&1; then
      ACTUAL=$(shasum -a 256 "${TMP_DIR}/${ARCHIVE}" | awk '{print $1}')
    else
      warn "No sha256 tool found — skipping checksum verification"
      ACTUAL="$EXPECTED"
    fi

    if [ "$EXPECTED" != "$ACTUAL" ]; then
      error "Checksum mismatch!\n  Expected: ${EXPECTED}\n  Got:      ${ACTUAL}"
    fi
    info "Checksum verified"
  else
    warn "Checksum not found for ${ARCHIVE} — skipping verification"
  fi

  # Extract
  info "Extracting..."
  tar -xzf "${TMP_DIR}/${ARCHIVE}" -C "$TMP_DIR"
  chmod +x "${TMP_DIR}/${BINARY}"

  # Install
  if [ -w "$INSTALL_DIR" ]; then
    mv "${TMP_DIR}/${BINARY}" "${INSTALL_DIR}/${BINARY}"
  else
    info "Installing to ${INSTALL_DIR} (requires sudo)..."
    sudo mv "${TMP_DIR}/${BINARY}" "${INSTALL_DIR}/${BINARY}"
  fi

  # Verify
  INSTALLED_VERSION=$("${INSTALL_DIR}/${BINARY}" version 2>/dev/null | head -1 || echo "unknown")
  printf "\n${GREEN}✅ RDS CLI installed successfully!${NC}\n"
  printf "   ${DIM}${INSTALLED_VERSION}${NC}\n"
  printf "   ${DIM}Location: ${INSTALL_DIR}/${BINARY}${NC}\n\n"
  printf "   Get started:\n"
  printf "     ${BOLD}rds check --name myapp${NC}\n"
  printf "     ${BOLD}rds health${NC}\n\n"
}

main
