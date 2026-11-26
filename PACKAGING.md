# Public agent packaging

This directory is the public drop for [Podstack-ai/podstack-cli-releases](https://github.com/Podstack-ai/podstack-cli-releases). The source repository that contains it is private, so nothing here is published by CI.

Copy the **contents** of `public/` into the root of `podstack-cli-releases`. Do not replace `install.sh` or the release assets already in that repo. After the copy, that public repo root should contain:

- `.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`
- `.cursor-plugin/plugin.json`
- `mcp.json` (Cursor plugin MCP config; the command is `podstack mcp serve`)
- `skills/*/SKILL.md`
- `server.json` (MCP Registry name `io.github.podstack-ai/podstack`)
- `smithery.yaml`
- `claude-desktop/manifest.json`
- `codex/config.toml.snippet`
- `gemini/settings.json`
- `npm/` (wrapper, `private: true`, not published)
- `docker/Dockerfile` (not pushed to a registry)
- `cursor-deeplink.txt`

Users install the CLI first (`install.sh` or a release tarball), then `podstack auth login`. Config files do not contain an API key. The MCP server reads `PODSTACK_API_KEY` or `~/.config/podstack/credentials.json`.

Agent guide: https://podstack.ai/agents.md

`podstack agent welcome` and the MCP `initialize` instructions print the same onboarding text.

## What not to do

Do not `npm publish`, do not `docker push`, do not run `mcp-publisher publish`, and do not submit a marketplace listing from CI. Saurav does each submission by hand after the public copy is in `podstack-cli-releases` and a `v1.1.0` release binary exists there. The pull request description lists every step.

## Marketplace submission checklist

Nothing below has been submitted.

1. **Claude Code.** After the copy, the public repo root has `.claude-plugin/marketplace.json` with the plugin source `./`. Saurav runs, in Claude Code: `/plugin marketplace add Podstack-ai/podstack-cli-releases`, then `/plugin install podstack@podstack`. Docs: https://code.claude.com/docs/en/plugins/publish
2. **Claude Desktop.** `claude-desktop/manifest.json` is a source manifest, not a packed `.mcpb`. Desktop extension listings are deprecated and the directory does not accept MCPB uploads. To list it, submit a plugin bundle at https://claude.ai/directory/manage (paid Claude plan, organization that owns the listing). Users can still install a packed bundle locally: `npx @anthropic-ai/mcpb pack` in a directory that contains this manifest, then double-click the `.mcpb`. Docs: https://claude.com/docs/connectors/building/mcpb
3. **Codex.** Copy `codex/config.toml.snippet` into `~/.codex/config.toml` and copy `skills/` to `~/.codex/skills` (or leave the skills in the repo). There is no Codex marketplace form. The snippet does not contain an API key.
4. **Cursor.** Submit the public repo at https://cursor.com/marketplace/publish. The repo root needs `.cursor-plugin/plugin.json`, `mcp.json`, and `skills/`. The install deeplink is in `cursor-deeplink.txt` (`cursor://anysphere.cursor-deeplink/mcp/install?name=podstack&config=...`). Docs: https://cursor.com/docs/reference/plugins
5. **Gemini CLI.** Merge `gemini/settings.json` into `~/.gemini/settings.json`. No separate registry.
6. **MCP Registry.** Publish the npm package first (`public/npm`, set `"private": false` only at publish time): `npm publish --access public` for `@podstack-ai/podstack-mcp`. Its `mcpName` is `io.github.podstack-ai/podstack`, matching `server.json`. Then, as an Owner of the GitHub org `Podstack-ai`, install `mcp-publisher` and run `mcp-publisher login github` with a classic PAT that has `read:org` (or GitHub Actions OIDC). Device login only grants a personal namespace and cannot publish `io.github.podstack-ai/*`. Then `mcp-publisher publish` from the directory that contains `server.json`. Docs: https://modelcontextprotocol.io/registry/quickstart and https://modelcontextprotocol.io/registry/authentication
7. **Smithery.** `smithery.yaml` is included because older Smithery docs asked for it. On 2026-10-31 Smithery shut down accounts, the CLI, and self-serve publish. https://www.smithery.ai/future says the site remains a curated directory. Do not expect `smithery mcp publish` to work. There is no submission URL to complete.
8. **Docker.** `docker/Dockerfile` downloads the public release tarball. Build and push only if a registry publish is wanted. Suggested image: `ghcr.io/podstack-ai/podstack-mcp:1.1.0`. This repo does not push it. `server.json` lists that image; drop the `oci` package entry if the registry schema rejects it before the image exists.
