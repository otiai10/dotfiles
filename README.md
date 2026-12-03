```sh
git clone git@github.com:otiai10/dotfiles.git
cd dotfiles
make install   # symlinks, git settings, mise + tools (safe to re-run)
exec zsh
```

## Layout

| Path | Used as |
|---|---|
| `zsh/zshrc` | `~/.zshrc` (symlink); sources the rest of `zsh/` |
| `vim/vimrc` | loaded via `VIMINIT`; `vim/` is prepended to `runtimepath` |
| `git/gitignore_global` | `core.excludesFile` |
| `config/` | mirrors `~/.config/` (`mise/config.toml`, `cmux/sidebars/*`) |

To move the repo later: `mv` it, then run `make link config` from the new location (dangling links are re-pointed).
