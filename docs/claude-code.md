# Claude Code

Config: `claude/`, linked into `~/.claude/` (`settings.json`, `CLAUDE.md`, `statusline.sh`, `hooks/`, `themes/`; MCP servers from `mcp/`).
Claude Code writes `settings.json` itself (`/config`, theme), so those changes show up in `git status`.

## `CLAUDE.md`

Working agreements for every project: small agreed steps, minimal changes, keep existing content, commit only when asked (explicit paths, `area: what changed` messages), never push unless asked, test before saying it's done.

## Settings

| Setting | Value |
|---|---|
| Theme | `custom:catppuccin-mocha` (`themes/catppuccin-mocha.json`, was `dark-ansi`) |
| Telemetry, error reporting, feedback surveys | Off |
| Terminal title | Not changed by Claude Code |
| Old sessions | Deleted after 30 days |
| Commit / PR attribution | None (no `Co-Authored-By`) |
| Extended thinking | Always on |
| Bypass-permissions mode | Disabled |

## Permissions

| | Rules |
|---|---|
| Never read | `.env*`, `secrets/`, `config/credentials.json`, `~/.ssh`, `~/.gitconfig.local`, `~/.config/gh`, `*.pem`, `*.key`, `id_rsa`, `id_ed25519` |
| Never edit | `.env*` |
| Never run | `dd`, `diskutil`, `mkfs`, `rm -rf` on `/`, `/*`, `~` or `$HOME` (also with `sudo`) |
| Ask first | `git push`, `git commit --amend`, `git reset`, `git checkout --`, `git stash drop/clear`, `git clean`, `rm -rf`, `chmod` |
| Allowed | `git add/commit/fetch`, `git stash list/show`, `git rev-parse`, `git remote -v`, `rg`, `jq`, `tree`, `sort`, `uniq`, `mkdir`, `touch`, `pip list` |

## Sandbox

Commands run sandboxed. `~/.ssh`, `~/.config/gh`, `~/.aws/credentials`, `~/.netrc`, `~/.npmrc` and `~/.docker/config.json` are blocked; `gh` runs outside the sandbox.
Secret environment variables (`GITHUB_TOKEN`, `GH_TOKEN`, `NPM_TOKEN`, `ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `AWS_*` and similar) are hidden from sandboxed commands.
Network: github.com, api.github.com, `*.githubusercontent.com`, pypi.org, files.pythonhosted.org.
The repo's remotes use SSH, so `git fetch/pull/push` fail inside the sandbox and Claude retries them outside (push asks first).

## sbx sandboxes (Docker Sandboxes)

An sbx sandbox is a Linux VM with its own `~/.claude`, so the Mac setup above isn't there.
`sbxc` (in `shell/functions.sh`) starts Claude in a sandbox for the current folder. The first time, it creates the sandbox with this repo (`$DOTFILES`) mounted read-only and runs `claude/sandbox-init.sh` inside it. After that, it re-attaches. The sandbox is named `claude-<folder>`; `sbxc <name>` uses your own name instead (run it with the same name to re-attach).
`claude/sandbox-init.sh` links the theme, status line, `CLAUDE.md` and the Python format hook, and merges a light part of `settings.json` (env, attribution, deny/ask rules, theme, status line, format hook) into the sandbox's own settings. It leaves out allow rules, the Claude sandbox, the macOS sound hooks and MCP servers.
For a sandbox created without `sbxc` that mounts this repo, run `./claude/sandbox-init.sh` in it once, then restart `claude`.

### Network in an sbx sandbox

The sbx proxy blocks outgoing traffic by default; a blocked request gets HTTP 403 with the reason in the body. When it says `Approval required for <host>`, approve it on the Mac while the sandbox keeps running:

```bash
sbx policy approval ls                                        # pending requests and their ids
sbx policy approval inspect <approval-id>                     # host, sandbox and the options
sbx policy approval respond <approval-id> --option <option-id>
```

`sbx policy ls` shows the active rules, `sbx policy log` the recent connections and why they were blocked.

## Hooks

| When | What happens |
|---|---|
| After Claude edits a file | `hooks/format-python.sh`: Ruff formats it, if it's Python |
| Claude finishes | `hooks/stop-notify.sh`: macOS notification with the Hero sound |
| Claude needs you | Glass sound |

## MCP servers

`claude/configure.sh` adds every `claude/mcp/<name>.json` as a user-scope server (`claude mcp add-json --scope user <name>`) unless `claude mcp get <name>` already finds it. Never put tokens in these files.

| Server | What it does | Needs |
|---|---|---|
| `playwright` | Drives a browser (open pages, click, screenshot) | Node/npx (nvm) |
| `markitdown` | Converts PDF, Word, Excel, HTML… to Markdown | uv (`uvx`) |

The company GitLab server is gitignored (`claude/mcp/gitlab.json`) so its URL stays out of the repo. Create it by hand on each machine:

```json
{ "type": "http", "url": "https://<company-gitlab-host>/api/v4/mcp" }
```

Then `./install.sh --skip-brew`, and in Claude Code `/mcp` → gitlab → log in in the browser (OAuth; the token stays out of any file).
To change a server: `claude mcp remove <name>`, then run the install again. Existing servers: `jq '.mcpServers' ~/.claude.json`.

If the login works but the server still fails:

- The URL must end in `/api/v4/mcp` (not just `/api/v4`).
- `curl -i https://<host>/api/v4/mcp`: 401 = endpoint exists; 404 = MCP not enabled on that GitLab (GitLab 18.x, Premium/Ultimate with Duo, beta features on: ask IT).
- Company TLS certificate: `export NODE_EXTRA_CA_CERTS=/path/to/company-root-ca.pem` (e.g. in `~/.zshrc.local`), restart Claude.
- Fallback transport: `claude mcp add --scope user gitlab -- npx -y mcp-remote https://<host>/api/v4/mcp`.
- Details: `claude --debug`, look for the gitlab lines.

## Status line

`statusline.sh` (needs `jq`): folder, git branch (`*` when there are uncommitted changes), model and session time on the first row; context use as a 10-block bar (yellow from 70 %, red from 90 %) and the cost at API prices (only an estimate on a Pro/Max plan) on the second.

## Elsewhere

- VS Code: `Shift-Enter` in the terminal is a new line ([editors.md](editors.md)); iTerm2 sends its own code for it too.
- tmux passes Claude Code's notifications through and tells `Shift-Enter` from `Enter`.
- Global git ignore: `.claude/settings.local.json`, `.claude/.cc-writes/`.
