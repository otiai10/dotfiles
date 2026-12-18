## Requirements

- macOS (zsh is the login shell by default; if yours is not, `make install`
  offers to switch it with `chsh -s /bin/zsh`)
- Xcode Command Line Tools: `xcode-select --install` (provides `git`, `make`
  and `python3`)
- [Homebrew](https://brew.sh), on your PATH (follow the `brew shellenv` step
  the installer prints at the end)

mise, Claude Code and Codex are installed by `make install`; you don't need them beforehand.

## Setup

Fork this repo, then:

```sh
git clone git@github.com:<you>/dotfiles.git
cd dotfiles
make install   # symlinks, git settings, mise + tools, Claude Code / Codex, login shell (safe to re-run)
exec zsh
```

`make install` asks y/N before replacing an existing file (it is kept as `*.bak`), before moving aside Ghostty's
`~/Library/Application Support/com.mitchellh.ghostty/config` (it would override `config/ghostty/config`),
before replacing your global gitignore setting (`core.excludesFile`; the old value
is printed), before switching the cmux sidebar to `workspaces-big`, before changing your login shell to zsh, and before installing mise, Claude Code
and Codex (Homebrew casks; update them with `brew upgrade`). `YES=1 make install` answers yes to everything.

Prompts and notes follow your locale at run time: Japanese when `DOTFILES_LANG`,
`LC_ALL`, `LC_MESSAGES` or `LANG` (first one set) starts with `ja`, otherwise English.
`zsh/zshrc` sets `LANG=ja_JP.UTF-8`, so re-runs from this zsh are in Japanese; to keep
English, run `DOTFILES_LANG=en make install` or change `LANG` in `zsh/zshrc`.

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
| `config/` | mirrors `~/.config/` (`mise/config.toml`, `ghostty/config`, `cmux/cmux.json`, `cmux/regroup`, `cmux/sidebars/*`) |
| `config/cmux-next/cmux-next.json` | cmux Next appearance, terminal tabs and sidebar notifications |
| `config/cmux-next/keybindings.json` | cmux Next keyboard shortcuts |
| `config/cmux/config.ghostty` | cmux-only Ghostty settings (`~/Library/Application Support/com.cmuxterm.app/config.ghostty`); overrides `ghostty/config` inside cmux |
| `cmuxterm/automations.json` | cmux automation rules (`~/.cmuxterm/`): runs `cmux/regroup` to group workspaces by repository |

Make it yours: edit `zsh/paths`, `zsh/aliases` and `config/mise/config.toml` freely.

To move the repo later: `mv` it, then run `make link config` from the new location (dangling links and the `core.excludesFile` setting are re-pointed).

## cmux Next

Run `make link` to link both files into `~/.config/cmux-next/`. If you already
have local settings, merge any changes you want to keep into the repo first.
The installer offers to back up each existing file before replacing it.

| Shortcut | Action |
|---|---|
| ⌘N | Open a new workspace with a terminal |
| ⇧⌘N | Open a new workspace with an agent chat |
| ⌘↑ / ⌘↓ | Select the previous or next sidebar item |

The arrow shortcuts leave the command palette and file explorer controls intact.
The `workspaces-big` custom sidebar and its selection step are for classic cmux.
