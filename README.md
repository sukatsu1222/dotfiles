# dotfiles

My dotfiles, managed with [mise](https://mise.jdx.dev/).

## Bootstrap a new machine

1. Install `git` and `mise` (see https://mise.jdx.dev/installing-mise.html)
2. `git clone <this repo> ~/.dotfiles`
3. `mise --cd ~/.dotfiles/config/mise bootstrap`

The config lives at `config/mise/config.toml`, so the `--cd` flag points mise
at that directory. `mise bootstrap` then:

- symlinks the dotfiles (`[dotfiles]`)
- clones machine-local caches (`[bootstrap.repos]`) and runs
  `[bootstrap.hooks.post-repos]` (zimfw, herdr plugins, TPM on Linux)
- applies macOS defaults (`[bootstrap.macos.defaults]`,
  `[bootstrap.hooks.pre-defaults]`)
- installs the tools in `[tools]`

GUI apps (Ghostty, Karabiner-Elements, Zed, ...) are not installed by mise;
install them separately.

## Layout

| Repo path            | Linked to             |
| -------------------- | --------------------- |
| `gitconfig`          | `~/.gitconfig`        |
| `gitignore_global`   | `~/.gitignore_global` |
| `zshenv`             | `~/.zshenv`           |
| `claude/`            | `~/.claude`           |
| `config/<name>/`     | `~/.config/<name>`    |

Directories are linked as a whole, so apps that rewrite their config files
(atomic save) do not break the link.

## Adding a config

1. Move the directory into the repo: `mv ~/.config/<name> ~/.dotfiles/config/<name>`
2. Add `"~/.config/<name>" = "../<name>"` to `[dotfiles]` in
   `config/mise/config.toml`
3. Create the link with `mise --cd ~/.dotfiles/config/mise dotfiles apply`
   (check with `mise --cd ~/.dotfiles/config/mise dotfiles status`)

If the app also writes caches or state into that directory, track only the
files you need with an allowlist in `.gitignore`, as done for `claude/`,
`config/herdr/`, `config/hunk/` and `config/zed/`:

```gitignore
config/<name>/*
!config/<name>/settings.json
```
