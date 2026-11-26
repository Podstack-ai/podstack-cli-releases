# Podstack CLI

Install the Podstack command-line tool and connect a coding agent. The binaries on this repo are the public releases. Create an API key at <https://podstack.ai/app/api-keys> (it starts with `ps_live_`), then run `podstack auth login`. Do not put the key in an MCP config file.

Agent guide: <https://podstack.ai/agents.md>

Release: <https://github.com/Podstack-ai/podstack-cli-releases/releases/tag/v1.1.0>

## Install

### macOS, Linux, and WSL

Intel and Apple Silicon, glibc and musl/Alpine, and WSL all use this installer. It picks `amd64` or `arm64`, checks the sha256, and installs `podstack`.

```sh
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh
```

The binary goes to `/usr/local/bin` when that directory is writable, otherwise `~/.local/bin`, which the installer adds to your shell startup file.

### Windows

In PowerShell:

```powershell
irm https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.ps1 | iex
```

This installs `podstack.exe` to `%LOCALAPPDATA%\Podstack\bin` and adds that folder to your user PATH. Open a new terminal afterwards.

### Direct downloads

| OS | Architecture | URL |
| --- | --- | --- |
| macOS Intel | amd64 | https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/podstack_darwin_amd64.tar.gz |
| macOS Apple Silicon | arm64 | https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/podstack_darwin_arm64.tar.gz |
| Linux, Alpine, WSL | amd64 | https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/podstack_linux_amd64.tar.gz |
| Linux, Alpine, WSL | arm64 | https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/podstack_linux_arm64.tar.gz |
| Windows | amd64 | https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/podstack_windows_amd64.zip |
| Windows | arm64 | https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/podstack_windows_arm64.zip |
| Checksums | | https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/checksums.txt |

Each Windows zip contains `podstack.exe`. Pin v1.1.0 by replacing `latest` with `download/v1.1.0`.

### Homebrew and Scoop

These files live in this repo. They are not submitted to the Homebrew or Scoop registries.

```sh
brew install --formula https://raw.githubusercontent.com/Podstack-ai/podstack-cli-releases/main/Formula/podstack.rb
```

```powershell
scoop install https://raw.githubusercontent.com/Podstack-ai/podstack-cli-releases/main/bucket/podstack.json
```

Check the install with `podstack --version`. It prints `1.1.0`.

## Connect an agent

`podstack agent welcome` prints the onboarding guide. `podstack agent connect <client>` prints a config that does not contain your API key. Add `--write` to save it. The MCP server is `podstack mcp serve`. On Windows the command is the same once `podstack.exe` is on PATH.

### Claude Code

```sh
claude mcp add podstack -- podstack mcp serve
```

Or, after the marketplace files in this repo are on `main`:

```text
/plugin marketplace add Podstack-ai/podstack-cli-releases
/plugin install podstack@podstack
```

### Claude Desktop

`podstack agent connect claude` prints the JSON. Save it to:

| OS | Config file |
| --- | --- |
| macOS | `~/Library/Application Support/Claude/claude_desktop_config.json` |
| Linux | `~/.config/Claude/claude_desktop_config.json` |
| Windows | `%APPDATA%\Claude\claude_desktop_config.json` |

### Codex

Add the block from `podstack agent connect codex` to:

| OS | Config file |
| --- | --- |
| macOS and Linux | `~/.codex/config.toml` |
| Windows | `%USERPROFILE%\.codex\config.toml` |

Copy `skills/` to `~/.codex/skills` (Windows: `%USERPROFILE%\.codex\skills`).

### Cursor

`podstack agent connect cursor` prints `.cursor/mcp.json` for the project and an install deeplink. The same file at user scope is `~/.cursor/mcp.json`, or `%USERPROFILE%\.cursor\mcp.json` on Windows. This repo also has `.cursor-plugin/plugin.json` and `mcp.json`.

### Gemini CLI

Merge the JSON from `podstack agent connect gemini` into:

| OS | Config file |
| --- | --- |
| macOS and Linux | `~/.gemini/settings.json` |
| Windows | `%USERPROFILE%\.gemini\settings.json` |

### Grok and other MCP clients

`podstack agent connect grok` writes a generic stdio config. Point the client at:

```json
{
  "command": "podstack",
  "args": ["mcp", "serve"]
}
```

A project copy lives at `.podstack/mcp.json`. Do not put `PODSTACK_API_KEY` in that file. The server reads `podstack auth login` or the `PODSTACK_API_KEY` environment variable.

## What the CLI can do

- GPU catalogue and live rates, instances, SSH, exec, and file copy
- Jobs, dedicated endpoints, a function list, and chat inference
- Project secrets, and the wallet when the API exposes it
- Billable commands require `--yes`. `--dry-run` previews the request.

Skills in `skills/` tell an agent to confirm before spending and never to print secrets.
