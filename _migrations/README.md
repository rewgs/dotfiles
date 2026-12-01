# Updating a machine

What to do on each machine to catch up with `main`. Update this when a machine is done.

| Machine | Using polka? | Last known state | Do |
| --- | --- | --- | --- |
| `rewgs-x1c11` | Yes | Up to date (2026-11-30) | Nothing |
| `rewgs-arch` | **No, not yet** | Probably from before polka (tag `pre-polka`) | [Without polka](#without-polka-rewgs-arch) |
| `rewgs-x2100` | Yes | Set up with polka, before `dots` was renamed to `config` | [With polka](#with-polka-rewgs-x2100) |
| `rewgs-2021-macbook-air` | No | Unknown | [MacBook](#macbook-rewgs-2021-macbook-air) |

The steps for arch and x2100 were rehearsed in a sandbox on x1c11, starting from `pre-polka` and from `c38eb82`. They haven't been run on the machines themselves.

## Before pulling (every machine)

1. `git status`: commit or stash anything of your own, and push any unpushed commits. Edits to files under a `dots` directory will have to follow those files to `config`.
2. `git log -1 --oneline`: note the commit, so you can get back to it.
3. `git ls-files --others --exclude-standard hypr/`: the old `hypr/setup.sh` left links to `common`'s files inside the host's directory (`binds`, `layouts.lua`, `theme.lua`, ...). Nothing needs them. Delete the ones that are symlinks, and the migration has less to warn about.
4. Have a terminal open already. Between the pull and the migration, links into `dots` are broken, so newly opened apps start without their config.

## Without polka: `rewgs-arch`

```sh
cd ~/dotfiles
git pull --ff-only
_migrations/dots-to-config.sh -n    # check what it'll do
_migrations/dots-to-config.sh       # moves leftovers, repoints links, makes the default theme files
tmux/scripts/setup.sh               # links anything new in tmux's config
```

- **Expect a warning** that `hypr/dots/rewgs-arch/themes` wasn't overwritten, if step 3 above was skipped. That's one of the old links: delete it (`rm hypr/dots/rewgs-arch/themes`, only if it's a symlink), then run the migration again. It exits 1 whenever it warns, but still does everything else.
- **Everything will be onedark.** Log out and in, or restart apps that are open.
- **neovim:** the first start may install plugins.
- **Check:** `fuzzel --check-config`, `hyprctl configerrors`, and open a kitty, ghostty, tmux, and nvim.

## With polka: `rewgs-x2100`

**First, make WeeChat's tracked files clean,** or git will refuse to pull. Theme switches change them, and which theme's colors are committed depends on the commit you're on. Do this before pulling, with the polka that's already installed:

1. Quit WeeChat, so it doesn't write the files again.
2. `polka theme`: note the current theme, to go back to it afterwards.
3. `git status weechat/`. If nothing's modified, skip to the commands below.
4. Run `git merge-base --is-ancestor 71b0654 HEAD && echo gruvbox-material || echo onedark`, and `polka theme set` the theme it prints.
5. `git status weechat/` again. Whatever is still modified is a real change of yours: commit it, or `git stash push weechat/`.

Then:

```sh
cd ~/dotfiles
git pull --ff-only
_migrations/dots-to-config.sh -n
_migrations/dots-to-config.sh            # safe to run again if it's been run before
polka/scripts/setup.sh --reinstall       # the old polka can't read the new dot.json files
polka setup --all -n                     # check the plan: nothing should say CONFLICT
polka setup --all
polka theme set <the theme you noted>
```

- If `polka/src` is left behind (an old submodule), delete it after checking there's no work of yours in it.
- WeeChat's config files will show as modified while the theme isn't onedark; see [its README](../weechat/README.md#quirk-theme-switches-change-tracked-files).
- Stopping partway is fine: the apps work without polka, with onedark.

## MacBook: `rewgs-2021-macbook-air`

Not ready. Its configs haven't been converted to theme layers, and nothing has been tested on macOS. See "Theme the MacBook" in [the main README's TODO](../README.md#todo), including what to check after the first pull. It needs `_migrations/dots-to-config.sh` right after pulling, like the others.

## After pulling from before `f275ec0` (every machine)

That commit stopped tracking links that are machine-specific, so pulling deletes them. The migration and setup scripts remake the ones the configs need. One they don't is `systemd/user/default.target.wants/pscircle.service`: if `~/.config/systemd` is linked into this repo and you use pscircle, run `systemctl --user enable pscircle`.

## Going back

Do this only if something's badly wrong; files you've changed since will need care.

```sh
git switch -c before-update <the commit you noted>    # or pre-polka
```

Then run each app's setup script from that commit (`<app>/scripts/setup.sh` or `<app>/setup.sh`), because the migration pointed the links at `config`, which that commit doesn't have. **Careful:** those old scripts delete whatever is in the way, including real files and directories.
