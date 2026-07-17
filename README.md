# Podstack CLI — Releases

Public release binaries and installer for the **Podstack CLI**. The CLI source lives in a private repo; this repo hosts only the built artifacts so that installation and update checks work without authentication.

## Install

```sh
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh
```

The installer detects your OS (Darwin/Linux) and CPU architecture (amd64/arm64), downloads the matching tarball, verifies its sha256, and installs `podstack` to `/usr/local/bin` (or `~/.local/bin`).

## Upgrade

```sh
podstack upgrade
```

See the [latest release](https://github.com/Podstack-ai/podstack-cli-releases/releases/latest) for all platform downloads.
