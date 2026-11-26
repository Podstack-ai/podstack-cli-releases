# Podstack CLI

Install the Podstack command-line tool and connect a coding agent in one command. The binaries on this repo are the public releases. Create an API key at <https://podstack.ai/app/api-keys> (it starts with `ps_live_`). The key stays in the CLI credentials file. Do not put it in an MCP config.

Agent guide: <https://podstack.ai/agents.md>

Release: <https://github.com/Podstack-ai/podstack-cli-releases/releases/tag/v1.2.0>

## Install

### macOS, Linux, and WSL

Intel and Apple Silicon, glibc and musl/Alpine, and WSL all use this installer. It picks `amd64` or `arm64`, checks the sha256, and installs `podstack`.

```sh
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh
```

The binary goes to `/usr/local/bin` when that directory is writable, otherwise `~/.local/bin`, which the installer adds to your shell startup file.

Install and connect an agent in the same command. Replace `claude` with `claude-desktop`, `codex`, `cursor`, `gemini`, `grok`, or `all`.

```sh
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh -s -- --connect claude
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh -s -- --connect claude-desktop
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh -s -- --connect codex
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh -s -- --connect cursor
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh -s -- --connect gemini
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh -s -- --connect grok
curl -fsSL https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh | sh -s -- --connect all
```

### Windows

In PowerShell:

```powershell
irm https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.ps1 | iex
```

This installs `podstack.exe` to `%LOCALAPPDATA%\Podstack\bin` and adds that folder to your user PATH. Open a new terminal afterwards.

Install and connect an agent. Replace `claude` with `claude-desktop`, `codex`, `cursor`, `gemini`, `grok`, or `all`.

```powershell
$env:PODSTACK_CONNECT='claude'; irm https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.ps1 | iex
```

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
| macOS / Linux installer | | https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.sh |
| Windows installer | | https://github.com/Podstack-ai/podstack-cli-releases/releases/latest/download/install.ps1 |

Each Windows zip contains `podstack.exe`. Pin v1.2.0 by replacing `latest` with `download/v1.2.0`.

### Homebrew and Scoop

These files live in this repo. They are not submitted to the Homebrew or Scoop registries.

```sh
brew install --formula https://raw.githubusercontent.com/Podstack-ai/podstack-cli-releases/main/Formula/podstack.rb
```

```powershell
scoop install https://raw.githubusercontent.com/Podstack-ai/podstack-cli-releases/main/bucket/podstack.json
```

Check the install with `podstack --version`. It prints `1.2.0`.

## Connect an agent

`podstack agent connect <agent>` signs in if needed, merges the Podstack MCP server into that agent's config, installs the five Podstack skills, writes `.podstack/AGENTS.md` in the current project, and checks the MCP handshake. Other servers already in the file are left in place. The original file is saved next to it as `<file>.podstack.bak`.

```sh
podstack agent connect claude
podstack agent connect claude-desktop
podstack agent connect codex
podstack agent connect cursor
podstack agent connect gemini
podstack agent connect grok
podstack agent connect --all
podstack agent connect claude --dry-run
podstack agent status
podstack agent disconnect claude
```

`--dry-run` and `--print` show the plan and write nothing. `podstack agent connect --all` sets up every installed agent. `podstack agent disconnect <agent>` restores the backups. The API key is never written into the agent config. On Windows the command is `podstack.exe` once that directory is on PATH.

`podstack mcp serve` is the server. An MCP client receives the welcome guide in the `initialize` instructions. The longer guide is <https://podstack.ai/agents.md>.

### Claude Code

```sh
podstack agent connect claude
```

| OS | Config | Skills |
| --- | --- | --- |
| macOS and Linux | `~/.claude.json` and the project `.mcp.json` | `~/.claude/skills/<name>/SKILL.md` |
| Windows | `%USERPROFILE%\.claude.json` and the project `.mcp.json` | `%USERPROFILE%\.claude\skills\<name>\SKILL.md` |

This is the same result as `claude mcp add podstack -- podstack mcp serve`.

The marketplace files in this repo are an extra option, not required:

```text
/plugin marketplace add Podstack-ai/podstack-cli-releases
/plugin install podstack@podstack
```

### Claude Desktop

```sh
podstack agent connect claude-desktop
```

| OS | Config file |
| --- | --- |
| macOS | `~/Library/Application Support/Claude/claude_desktop_config.json` |
| Linux | `~/.config/Claude/claude_desktop_config.json` |
| Windows | `%APPDATA%\Claude\claude_desktop_config.json` |

The project guide is `.podstack/AGENTS.md`.

### Codex

```sh
podstack agent connect codex
```

| OS | Config | Skills and instructions |
| --- | --- | --- |
| macOS and Linux | `~/.codex/config.toml` | `~/.codex/skills`, `~/.codex/AGENTS.md`, `~/.codex/prompts/podstack.md` |
| Windows | `%USERPROFILE%\.codex\config.toml` | `%USERPROFILE%\.codex\skills`, `%USERPROFILE%\.codex\AGENTS.md`, `%USERPROFILE%\.codex\prompts\podstack.md` |

### Cursor

```sh
podstack agent connect cursor
```

| OS | Config | Rules |
| --- | --- | --- |
| macOS and Linux | `~/.cursor/mcp.json` and the project `.cursor/mcp.json` | `~/.cursor/rules` and the project `.cursor/rules` |
| Windows | `%USERPROFILE%\.cursor\mcp.json` and the project `.cursor\mcp.json` | `%USERPROFILE%\.cursor\rules` and the project `.cursor\rules` |

The command also prints a Cursor install deeplink. This repo has `.cursor-plugin/plugin.json` and `mcp.json`.

### Gemini CLI

```sh
podstack agent connect gemini
```

| OS | Config | Instructions |
| --- | --- | --- |
| macOS and Linux | `~/.gemini/settings.json` | `~/.gemini/GEMINI.md` |
| Windows | `%USERPROFILE%\.gemini\settings.json` | `%USERPROFILE%\.gemini\GEMINI.md` |

### Grok and other MCP clients

```sh
podstack agent connect grok
```

| OS | Config | Skills |
| --- | --- | --- |
| macOS and Linux | `~/.podstack/mcp.json` and the project `.podstack/mcp.json` | `~/.podstack/skills` |
| Windows | `%USERPROFILE%\.podstack\mcp.json` and the project `.podstack\mcp.json` | `%USERPROFILE%\.podstack\skills` |

The server command is `podstack` with args `mcp` and `serve`. Do not put `PODSTACK_API_KEY` in that file. The server reads `podstack auth login` or the `PODSTACK_API_KEY` environment variable.

## What the CLI can do

- GPU catalogue and live rates, instances, SSH, exec, and file copy
- Jobs, dedicated endpoints, a function list, and chat inference
- Project secrets, and the wallet when the API exposes it
- Billable commands require `--yes`. `--dry-run` previews the request.

The five skills tell an agent to confirm before spending and never to print secrets: provision a GPU, run on a GPU, call inference, train by submitting a job, and check cost.
