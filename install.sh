#!/bin/bash
set -e

# Shipeed CLI installer
# Usage: curl -fsSL https://raw.githubusercontent.com/shipeed/shipeed-cli/main/install.sh | bash

REPO="shipeed/shipeed-cli"
INSTALL_DIR="/usr/local/bin"

# Detect OS and architecture
OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

case "$ARCH" in
  x86_64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *) echo "Unsupported architecture: $ARCH"; exit 1 ;;
esac

case "$OS" in
  darwin) BINARY="shipeed-darwin-${ARCH}" ;;
  linux) BINARY="shipeed-linux-${ARCH}" ;;
  *) echo "Unsupported OS: $OS"; exit 1 ;;
esac

# Get latest release
LATEST=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" | grep '"tag_name"' | sed -E 's/.*"([^"]+)".*/\1/')

if [ -z "$LATEST" ]; then
  echo "Failed to get latest release"
  exit 1
fi

DOWNLOAD_URL="https://github.com/${REPO}/releases/download/${LATEST}/${BINARY}"

echo "Installing Shipeed CLI ${LATEST}..."
echo "  OS: ${OS}, Arch: ${ARCH}"

# Download
curl -fsSL "$DOWNLOAD_URL" -o /tmp/shipeed

# Install
chmod +x /tmp/shipeed
sudo mv /tmp/shipeed "${INSTALL_DIR}/shipeed"

# Sign on macOS
if [ "$OS" = "darwin" ]; then
  sudo codesign -s - -f "${INSTALL_DIR}/shipeed" 2>/dev/null || true
fi

echo ""
echo "Shipeed CLI installed successfully!"
echo "  Run: shipeed --version"
echo "  Get started: shipeed auth login"
