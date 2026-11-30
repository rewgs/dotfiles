# polka

Config for [polka](https://github.com/rewgs/polka), my dotfiles manager. [`setup.sh`](./scripts/setup.sh) symlinks [`config/polka.json`](./config/polka.json) to `~/.config/polka.json`, where polka reads it.

- **`themes`**: the themes `polka theme` offers, in the order `toggle` and the theme menu use. An app has a theme if its base theme file exists (see the `theme` section of each app's `dot.json`); if it has neither the theme nor its `fallback`, it's left alone. A fallback doesn't need to be listed itself: `gruvbox` (only tmux has it) isn't offered on its own.
- **`dotfiles`**: where these dotfiles are, for when `$DOTFILES` isn't set (e.g. when polka runs from an app launcher).
- **`install.method`**: how `setup.sh` installs polka (see below).

See [Themes](../README.md#themes) in the main README.

## Installing polka

[`setup.sh`](./scripts/setup.sh) links the config, then runs [`install/install.sh`](./scripts/install/install.sh), which makes sure polka is installed, from the **latest commit on its `main` branch**.

| Situation | What happens |
| --- | --- |
| polka isn't installed | It's installed. |
| polka is installed at the latest commit | Nothing. |
| polka is installed at another commit (e.g. one you built yourself) | It's reported and left alone. `--reinstall` updates it. |

Options (`setup.sh` passes these along; `--no-install` skips installing altogether):

| Option | |
| --- | --- |
| `--method <name>` | How to install (see below). Default: `$POLKA_INSTALL_METHOD`, else `install.method` in [`polka.json`](./config/polka.json). |
| `--ref <ref>` | Install a branch, tag, or commit. Default: `main`. |
| `--reinstall` | Install even if polka is already installed. |
| `--check` | Only report; exit 1 if polka is missing or not at the latest commit. |
| `-n`, `--dry-run` | Show what would happen. |

Environment: `POLKA_BINDIR` (default `~/.local/bin`), `POLKA_REPO` (default the GitHub repo), `POLKA_SRC` (the `clone` method's checkout, default `~/src/polka`), `DESKTOP=0` (skip the app launcher entry).

### Methods

Each method is one file in [`install/methods/`](./scripts/install/methods). Both need `git` and `go`; `clone` also needs `make`.

Polka's repo is public, so no GitHub credentials are needed. `go-install` tries Go's public module proxy first; if that can't provide the commit yet (the proxy can lag a few minutes behind a push), it fetches straight from GitHub instead.

| Method | How |
| --- | --- |
| `clone` | Clones polka into `$POLKA_SRC`, checks out the commit, and runs `make install`. Won't touch a checkout with uncommitted changes. |
| `go-install` | `go install github.com/rewgs/polka/cmd/polka@<commit>`, with no checkout. |

To add a method (e.g. a package manager), add `install/methods/<name>.sh` defining:

- `method_check`: exit status 0 if the method can run here; otherwise print why.
- `method_install <commit>`: install polka at `<commit>` into `$POLKA_BINDIR`.

See the header of [`install/install.sh`](./scripts/install/install.sh) for the helpers they can use.
