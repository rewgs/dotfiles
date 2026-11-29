# polka

Config for [polka](https://github.com/rewgs/polka), my dotfiles manager. [`setup.sh`](./setup.sh) symlinks `dots/` to `~/.config/polka`, where polka reads [`config.json`](./dots/config.json).

- **`themes`**: the themes `polka theme` offers, in the order `toggle` and the theme menu use. An app has a theme if its base theme file exists (see the `theme` section of each app's `dot.json`); if it has neither the theme nor its `fallback`, it's left alone. A fallback doesn't need to be listed itself: `gruvbox` (only tmux has it) isn't offered on its own.
- **`dotfiles`**: where these dotfiles are, for when `$DOTFILES` isn't set (e.g. when polka runs from an app launcher).

See [Themes](../README.md#themes) in the main README.

## Installing polka

[`setup.sh`](./setup.sh) links the config, then runs [`install/install.sh`](./install/install.sh), which makes sure polka is installed **at the version these dotfiles pin**: the commit the [`src`](./src) submodule points at. It reads the pin from git, so it works even when the submodule isn't checked out.

| Situation | What happens |
| --- | --- |
| polka isn't installed | It's installed, at the pinned commit. |
| polka is installed at the pinned commit | Nothing. |
| polka is installed at another commit (e.g. one you built yourself) | It's reported and left alone. `--reinstall` replaces it. |

Options (`setup.sh` passes these along; `--no-install` skips installing altogether):

| Option | |
| --- | --- |
| `--method <name>` | How to install (see below). Default: `$POLKA_INSTALL_METHOD`, else [`install/method`](./install/method). |
| `--ref <ref>` | Install a branch, tag, or commit instead of the pinned commit, e.g. `--ref main`. |
| `--reinstall` | Install even if polka is already installed. |
| `--check` | Only report; exit 1 if polka is missing or not at the wanted commit. |
| `-n`, `--dry-run` | Show what would happen. |

Environment: `POLKA_BINDIR` (default `~/.local/bin`), `POLKA_REPO` (default the GitHub repo), `POLKA_SRC` (the `clone` method's checkout, default `~/src/polka`), `DESKTOP=0` (skip the app launcher entry).

### Methods

Each method is one file in [`install/methods/`](./install/methods). All of them need `git`; the build ones also need `go` and `make`.

**The polka repo is private**, so every method needs your GitHub access. These dotfiles get it through an SSH key plus git's `url.git@github.com:.insteadOf https://github.com/` rewrite, which turns the submodule's HTTPS URL into SSH. On a machine without both, fetching polka fails with an authentication error. `go-install` also tells Go the module is private (`GOPRIVATE`), so Go fetches it with git instead of through the public module proxy, which can't see it.

| Method | How |
| --- | --- |
| `submodule` (default) | Checks out the `src` submodule at the pinned commit and runs `make install` there. |
| `clone` | Clones polka into `$POLKA_SRC`, checks out the commit, and runs `make install`. Won't touch a checkout with uncommitted changes. |
| `go-install` | `go install github.com/rewgs/polka/cmd/polka@<commit>`, with no checkout. |

To add a method (e.g. a package manager), add `install/methods/<name>.sh` defining:

- `method_check`: exit status 0 if the method can run here; otherwise print why.
- `method_install <commit>`: install polka at `<commit>` into `$POLKA_BINDIR`.

See the header of [`install/install.sh`](./install/install.sh) for the helpers they can use.

### Updating the pin

After pushing new polka commits:

```sh
git -C polka/src fetch && git -C polka/src checkout <commit>
git add polka/src && git commit -m "polka: bump to <commit>"
```

The pinned commit has to be on GitHub, or other machines can't fetch it.
