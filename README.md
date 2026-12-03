```sh
git clone git@github.com:otiai10/dotfiles.git ~/proj/misc/dotfiles   # any location works
cd ~/proj/misc/dotfiles
make install   # symlinks, git/macOS settings, mise + tools (safe to re-run)
exec zsh
```

Run `make link` / `make config` / `make tools` to do just one part.

## Layout

| Path | Used as |
|---|---|
| `zsh/zshrc` | `~/.zshrc` (symlink); sources the rest of `zsh/` |
| `vim/vimrc` | loaded via `VIMINIT`; `vim/` is prepended to `runtimepath` |
| `git/gitignore_global` | `core.excludesFile` |
| `vscode/settings.json` | VS Code user settings (symlink) |
| `config/` | mirrors `~/.config/` (`mise/config.toml`, `cmux/sidebars/*`) |

To move the repo later: `mv` it, then run `make link config` from the new location (dangling links are re-pointed).
