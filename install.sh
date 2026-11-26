#!/bin/sh
# install.sh — install the latest podstack release.
#
# Works on macOS (Intel and Apple Silicon), Linux (amd64 and arm64, glibc or
# musl/Alpine), and WSL. Windows uses install.ps1.
#
#   curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh
#
# Install and connect an agent (or "all") in the same command:
#
#   curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh -s -- --connect claude
#
# Environment:
#   PODSTACK_VERSION      tag to install, e.g. v1.2.0 (default: latest release)
#   PODSTACK_INSTALL_DIR  install directory (default: /usr/local/bin or ~/.local/bin)
#   PODSTACK_CONNECT      agent to connect after install (claude, claude-desktop, codex, cursor, gemini, grok, or all)

set -eu

REPO="Podstack-ai/podstack-cli-releases"
GH_API="https://api.github.com/repos/${REPO}"
GH_DL="https://github.com/${REPO}/releases/download"

err() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }
note() { printf '==> %s\n' "$*"; }

CONNECT=${PODSTACK_CONNECT:-}
while [ $# -gt 0 ]; do
  case "$1" in
    --connect)
      [ $# -ge 2 ] || err "--connect requires an agent name or all"
      CONNECT=$2
      shift 2
      ;;
    --connect=*)
      CONNECT=${1#--connect=}
      [ -n "$CONNECT" ] || err "--connect requires an agent name or all"
      shift
      ;;
    *)
      err "unknown argument: $1"
      ;;
  esac
done

uname_s=$(uname -s 2>/dev/null || echo unknown)
uname_m=$(uname -m 2>/dev/null || echo unknown)

case "$uname_s" in
  Darwin) OS=darwin ;;
  Linux)  OS=linux ;;
  MINGW*|MSYS*|CYGWIN*)
    err "this installer is for macOS and Linux. On Windows, in PowerShell: irm https://github.com/${REPO}/releases/latest/download/install.ps1 | iex"
    ;;
  *) err "unsupported OS: $uname_s" ;;
esac

case "$uname_m" in
  x86_64|amd64)  ARCH=amd64 ;;
  arm64|aarch64) ARCH=arm64 ;;
  *) err "unsupported architecture: $uname_m" ;;
esac

if [ "$OS" = "linux" ] && [ -r /proc/version ] && grep -qi microsoft /proc/version 2>/dev/null; then
  note "WSL detected. Installing the Linux build."
fi

VERSION=${PODSTACK_VERSION:-}
if [ -z "$VERSION" ]; then
  note "Fetching latest release tag"
  VERSION=$(curl -fsSL "${GH_API}/releases/latest" | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n 1)
  [ -n "$VERSION" ] || err "could not determine the latest release tag"
fi
note "Installing podstack ${VERSION} for ${OS}/${ARCH}"

TARBALL="podstack_${OS}_${ARCH}.tar.gz"
TMP=$(mktemp -d 2>/dev/null || mktemp -d -t podstack)
trap 'rm -rf "$TMP"' EXIT

note "Downloading ${TARBALL}"
curl -fSL --connect-timeout 15 --retry 3 --retry-delay 2 \
  -o "${TMP}/${TARBALL}" "${GH_DL}/${VERSION}/${TARBALL}" \
  || err "download failed: ${GH_DL}/${VERSION}/${TARBALL}"

note "Downloading checksums.txt"
curl -fsSL --connect-timeout 15 --retry 3 --retry-delay 2 \
  -o "${TMP}/checksums.txt" "${GH_DL}/${VERSION}/checksums.txt" \
  || err "checksum file download failed"

note "Verifying sha256"
EXPECTED=$(awk -v file="$TARBALL" '
  {
    name = $NF
    sub(/^\*/, "", name)
    if (name == file) { print $1; exit }
  }
' "${TMP}/checksums.txt")
[ -n "$EXPECTED" ] || err "no checksum entry for ${TARBALL}"

if command -v sha256sum >/dev/null 2>&1; then
  ACTUAL=$(sha256sum "${TMP}/${TARBALL}" | awk '{print $1}')
elif command -v shasum >/dev/null 2>&1; then
  ACTUAL=$(shasum -a 256 "${TMP}/${TARBALL}" | awk '{print $1}')
else
  err "neither sha256sum nor shasum found; cannot verify integrity"
fi
[ "$EXPECTED" = "$ACTUAL" ] || err "checksum mismatch: expected $EXPECTED got $ACTUAL"

note "Extracting"
tar -xzf "${TMP}/${TARBALL}" -C "$TMP"
[ -f "${TMP}/podstack" ] || err "tarball did not contain a podstack binary"
chmod +x "${TMP}/podstack"

INSTALL_DIR=${PODSTACK_INSTALL_DIR:-}
if [ -z "$INSTALL_DIR" ]; then
  if { [ -d /usr/local/bin ] && [ -w /usr/local/bin ]; } || { mkdir -p /usr/local/bin 2>/dev/null && [ -w /usr/local/bin ]; }; then
    INSTALL_DIR="/usr/local/bin"
  else
    INSTALL_DIR="${HOME}/.local/bin"
    note "Installing to ${INSTALL_DIR}"
  fi
fi
mkdir -p "$INSTALL_DIR" || err "could not create ${INSTALL_DIR}"

mv "${TMP}/podstack" "${INSTALL_DIR}/podstack"
note "Installed: ${INSTALL_DIR}/podstack"

case ":${PATH}:" in
  *":${INSTALL_DIR}:"*) ;;
  *)
    note "Adding ${INSTALL_DIR} to PATH for new shells"
    line="export PATH=\"${INSTALL_DIR}:\$PATH\" # added by podstack install.sh"
    if [ "$OS" = "darwin" ]; then
      rc_list="${HOME}/.zprofile ${HOME}/.zshrc"
    else
      rc_list="${HOME}/.profile ${HOME}/.bashrc"
    fi
    for rc in $rc_list; do
      if [ -f "$rc" ] && grep -q "added by podstack install.sh" "$rc" 2>/dev/null; then
        continue
      fi
      if [ ! -e "$rc" ] && [ "$rc" != "${HOME}/.profile" ] && [ "$rc" != "${HOME}/.zprofile" ]; then
        continue
      fi
      printf '\n%s\n' "$line" >> "$rc" 2>/dev/null || true
    done
    note "Open a new terminal, or run: export PATH=\"${INSTALL_DIR}:\$PATH\""
    ;;
esac

"${INSTALL_DIR}/podstack" version

if [ -n "$CONNECT" ]; then
  export PATH="${INSTALL_DIR}:${PATH}"
  note "Connecting ${CONNECT}"
  if [ "$CONNECT" = "all" ]; then
    "${INSTALL_DIR}/podstack" agent connect --all
  else
    "${INSTALL_DIR}/podstack" agent connect "$CONNECT"
  fi
fi
