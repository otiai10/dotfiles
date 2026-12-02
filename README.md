```sh
git clone git@github.com:otiai10/dotfiles.git ~/.dotfiles   # any location works
cd ~/.dotfiles
make install   # symlinks, git/macOS settings, mise + tools (safe to re-run)
exec zsh
```

Run `make link` / `make config` / `make tools` to do just one part.

To move the repo later: `mv` it, `rm ~/.zshrc ~/.config/mise/config.toml` (and other old links), then `make link config`.
