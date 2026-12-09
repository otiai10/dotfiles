## Requirements

- macOS with zsh (the default shell)
- [Homebrew](https://brew.sh)

## Setup

Fork this repo, then:

```sh
git clone git@github.com:<you>/dotfiles.git
cd dotfiles
make install   # symlinks, git settings, mise + tools, Claude Code / Codex (safe to re-run)
exec zsh
```

`make install` asks y/N before replacing an existing file (it is kept as `*.bak`)
and before installing mise, Claude Code and Codex (Homebrew casks; update them with
`brew upgrade`). `YES=1 make install` answers yes to everything.

## Where each tool comes from

Every tool has exactly one install source. Before adding a tool, pick it with this rule:

| Use | When | Examples | Add it to |
|---|---|---|---|
| **mise** | Language runtimes and project tooling whose version can differ per project | go, node, pnpm, ecspresso | `config/mise/config.toml` |
| **Homebrew** | Standalone apps used the same way everywhere, always on the latest version | Claude Code, Codex (casks) | `scripts/tools.sh` |

- Don't install the same tool from two sources (e.g. `pnpm add -g`, `npm i -g`, or a
  `curl | sh` installer next to mise/Homebrew): PATH order then decides which copy runs.
- No global packages via pnpm/npm. A CLI that ships as an npm package goes to mise
  (`"npm:<pkg>" = "latest"`) or Homebrew, following the rule above.
- Versions are `latest`; pin a version per project (`mise.toml` in that repo), not here.

## Layout

| Path | Used as |
|---|---|
| `zsh/zshrc` | `~/.zshrc` (symlink); sources the rest of `zsh/` |
| `zsh/zshenv` | `~/.zshenv` (symlink); makes Homebrew and mise tools visible to non-interactive shells |
| `vim/vimrc` | loaded via `VIMINIT`; `vim/` is prepended to `runtimepath` |
| `git/gitignore_global` | `core.excludesFile` |
| `config/` | mirrors `~/.config/` (`mise/config.toml`, `cmux/cmux.json`, `cmux/regroup`, `cmux/sidebars/*`) |
| `cmuxterm/automations.json` | cmux automation rules (`~/.cmuxterm/`): runs `cmux/regroup` to group workspaces by repository |

Make it yours: edit `zsh/paths`, `zsh/aliases` and `config/mise/config.toml` freely.

To move the repo later: `mv` it, then run `make link config` from the new location (dangling links are re-pointed).
