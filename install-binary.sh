#!/usr/bin/env sh
set -e

PROJECT_NAME="aeg-downloader"
RELEASE_VERSION="0.0.3"
PAGES_BASE_URL="https://github.com/mdsd-devops/aeg-downloader-helm-plugin/"

initArch() {
  ARCH=$(uname -m)
  case $ARCH in
  armv5*) ARCH="armv5" ;;
  armv6*) ARCH="armv6" ;;
  armv7*) ARCH="armv7" ;;
  aarch64) ARCH="arm64" ;;
  x86) ARCH="386" ;;
  x86_64) ARCH="amd64" ;;
  i686) ARCH="386" ;;
  i386) ARCH="386" ;;
  ppc64le) ARCH="ppc64le" ;;
  s390x) ARCH="s390x" ;;
  esac
}

initOS() {
  OS=$(uname -s)

  case "$OS" in
  Windows_NT) OS='windows' ;;
  # Msys support
  MSYS*) OS='windows' ;;
  # Minimalist GNU for Windows
  MINGW*) OS='windows' ;;
  CYGWIN*) OS='windows' ;;
  Darwin) OS='darwin' ;;
  Linux) OS='linux' ;;
  esac
}

mkTempDir() {
  TEMP_WORKSPACE="$(mktemp -d -t "${PROJECT_NAME}-XXXXXX")"
  trap 'rm -rf "$TEMP_WORKSPACE"' EXIT
}

verifySupported() {
  supported="linux-amd64\nlinux-arm64\ndarwin-arm64"
  if ! echo "${supported}" | grep -q "${OS}-${ARCH}"; then
    echo "No prebuild binary for ${OS}-${ARCH}."
    exit 1
  fi

  if
    ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1
  then
    echo "Either curl or wget is required"
    exit 1
  fi
}

downloadPackage() {
  DOWNLOAD_URL="${PAGES_BASE_URL}/releases/download/v${RELEASE_VERSION}/aeg-downloader-helm-plugin-${OS}_${ARCH}.tar.gz"
  PLUGIN_TMP_FILE="${TEMP_WORKSPACE}/${PROJECT_NAME}.tgz"
  echo "PLUGIN_TMP_FILE: $PLUGIN_TMP_FILE"
  echo "Downloading $DOWNLOAD_URL"

  if
    command -v curl >/dev/null 2>&1
  then
    curl -sSf -L "$DOWNLOAD_URL" >"$PLUGIN_TMP_FILE"
  elif
    command -v wget >/dev/null 2>&1
  then
    wget -q -O - "$DOWNLOAD_URL" >"$PLUGIN_TMP_FILE"
  fi
}

installFile() {
  mkdir -p "$HELM_PLUGIN_DIR/$PROJECT_NAME"
  echo "Extracting $PLUGIN_TMP_FILE to $HELM_PLUGIN_DIR/$PROJECT_NAME"
  tar xzf "$PLUGIN_TMP_FILE" -C "$HELM_PLUGIN_DIR/$PROJECT_NAME"
}

initArch
initOS

echo "OS: $OS"
echo "ARCH: $ARCH"

mkTempDir
verifySupported

downloadPackage
installFile
