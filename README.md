## Requirements

- macOS with zsh (the default shell)
- [Homebrew](https://brew.sh)

## Setup

Fork this repo, then:

```sh
git clone git@github.com:<you>/dotfiles.git
cd dotfiles
make install   # symlinks, git settings, mise + tools, pnpm / Claude Code / Codex (safe to re-run)
exec zsh
```

`make install` asks y/N before replacing an existing file (it is kept as `*.bak`)
and before installing mise, pnpm, Claude Code and Codex (via Homebrew; update them with
`brew upgrade`). `YES=1 make install` answers yes to everything.

## Layout

| Path | Used as |
|---|---|
| `zsh/zshrc` | `~/.zshrc` (symlink); sources the rest of `zsh/` |
| `zsh/zshenv` | `~/.zshenv` (symlink); makes Homebrew and mise tools visible to non-interactive shells |
| `vim/vimrc` | loaded via `VIMINIT`; `vim/` is prepended to `runtimepath` |
| `git/gitignore_global` | `core.excludesFile` |
| `config/` | mirrors `~/.config/` (`mise/config.toml`, `cmux/sidebars/*`) |

Make it yours: edit `zsh/paths`, `zsh/aliases` and `config/mise/config.toml` freely.

To move the repo later: `mv` it, then run `make link config` from the new location (dangling links are re-pointed).
