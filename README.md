# dotfiles

This repo contains any and all dotfiles, configuration files, etc.

Each application follows a similar structure:

```
dotfiles
├── polka           -> polka's own config, polka.json (linked to ~/.config/polka.json). Not a dot.
└── app
    ├── config      -> The app's actual dotfiles/config files/etc.
    ├── dot.json    -> Describes the app for polka: where its config goes, its theme files, etc.
    ├── README.md   -> Useful for
    └── scripts
        └── setup.sh -> Symlinks dotfiles to where they need to be; usually ~/.config/${appName}.
```

Most `config` directories are flat, but some are more complicated. For example, I've set up [`neovim`](./nvim) to choose its dotfiles by the current machine's `$HOST`.

## Setup

Clone this repo to `~/dotfiles`, then run the `setup` script in the `scripts` directory of each app you want. That's all; nothing else needs to be installed. Scripts only replace symlinks: if a real file or directory is in the way, they stop and say so. Apps use the `onedark` theme.

Updating a machine that was already set up: see [`_migrations/README.md`](./_migrations/README.md). In short, after pulling: run `_migrations/dots-to-config.sh` if the machine was set up before `dots` directories were renamed to `config`; otherwise `_scripts/default-themes.sh` (fuzzel, waybar, wayle, and btop need the theme files it makes). Re-run tmux's setup script if its host directory gained files.

[`polka`](https://github.com/rewgs/polka) is my dotfiles manager. **It's optional:** it can set up the apps that have a `dot.json`, and it switches themes (see [Themes](#themes)), but everything has to work without it. `_scripts/check-without-polka.sh` checks that, in a sandbox; run it after changing a setup script or how a theme is loaded. An app's links are described in both its setup script and its `dot.json`, so change both.

**shell:** [zsh](./zsh)

**editor:** [neovim](./nvim)

## Linux

- **Window manager:** [`hyprland`](./hypr). It's the best I've ever used by a mile.
- **Bar:**[`wayle`](./wayle). Way using [`waybar`](./waybar) and was very happy with it, but one day it began crashing Hyprland and I couldn't figure out why. Switched to `wayle` and it's been working fine.
- I'm using `hyprlock` and `hypridle` for screen lock and sleep, respectively, as well as `kanshi` for dynamically turning on/off my laptop display on my Thinkpad X1 Carbon when plugging into my 4k display (I like using one display, no more, no less). Unfortunately turning _off_ the external display causes...something to crash (not sure if the problem lies with `kanshi`, `hyprlock`, or `hyprland` itself), resulting in the Wayland "red screen of death," so that's fun. For now, I'm just careful, I guess.

## macOS

- **Window manager:** I achieve tiling functionality via [Phoenix](./phoenix). I tried [`yabai`](./yabai)/[`skhd`](./skhd), [`Aerospace`](./aerospace), etc, but I didn't click with them -- they all feel "tacked on," nowhere near as smooth as a native tiling window manager on Linux. Global key bindings are configured via [Hammerspoon](./hammerspoon). I used to use it for window tiling as well, but it doesn't handle snapping non-native apps as well as Phoenix. I use Rectangle with all key commands disabled so that mouse-driven, Windows-esque window snapping is available when needed. Previously, I used Karabiner-Elements to remap Caps Lock to "Hyper" (Command + Control) when held down, and Escape when tapped. However, this never worked _quite_ perfectly -- for example, some apps will capture the Escape signal no matter what, sometimes cancelling out of focused windows. Ultimately there were too many edge cases bugging me, so I got rid of it, but my [config](./karabiner/) is still available for those interested.
- **Bar:** I use Bartender to clean up the Menu Bar, but might switch to [Ice](https://github.com/jordanbaird/Ice).
- I use [Contexts](https://contexts.co/) in place of `Cmd+Tab`; this is, unfortunately, not configured via dotfiles, but it's a great app so it's worth mentioning.

## Windows

- [`komorebi`](./komorebi/) is handling the tiling window management and bar. My setup is very close to stock.

## Themes

Every themable app switches between the same themes with one [`polka`](github.com/rewgs/polka) command:

```sh
polka theme                         # print the current theme
polka theme list                    # themes, and which apps have each
polka theme set gruvbox-material    # switch everything
polka theme toggle                  # switch to the next theme
polka theme apply                   # re-apply the current theme (after editing an override, on a new machine, ...)
polka theme set onedark -n          # dry run: show what would change
polka theme set onedark --only kitty,tmux
```

Or from fuzzel: type `theme`, press enter, and pick a theme from the menu (or `toggle`). Polka's `make install` adds that launcher entry.

Themes: `onedark` and `gruvbox-material` (dark, hard contrast, material foreground). Running apps pick up the change live; see the table below for the exceptions.

### How it works

Each app's colors come from up to three **layers**, applied in order, so later layers win:

| Layer    | What it's for                | Where it lives (typically)                       |
| -------- | ---------------------------- | ------------------------------------------------ |
| `base`   | The theme itself.            | `app/config/common/themes/<theme>.<ext>`           |
| `common` | My tweaks, on every host.    | `app/config/common/themes/overrides/<theme>.<ext>` |
| `host`   | My tweaks, on one host only. | `app/config/<host>/themes/overrides/<theme>.<ext>` |

Only `base` is required. The exact paths for each app are in the `theme` section of its `dot.json`.

The rule I've held every app to: **a theme is a file in the app's own config format, loaded through the app's own include/import/theme mechanism.** The only thing in an app's config that's about polka is where the layers are, and it works without them (see [Without polka](#without-polka)). Polka just points each layer at the right file and then runs the app's normal reload command. The pointers are symlinks in `~/.local/state/polka/theme/<app>/` (e.g. `base.conf`, `common.conf`, `host.conf`), and the app's config includes all three. A layer with no file points at an empty file, so the includes never break. That state is per machine and never in git.

| App      | How it loads the layers                                                                                       | Live reload                                                                    |
| -------- | ------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------ |
| kitty    | `include`                                                                                                     | `SIGUSR1`                                                                      |
| ghostty  | `config-file = ?...`                                                                                          | `SIGUSR2`                                                                      |
| wezterm  | `common/theme.lua` merges the layers (Lua tables of config keys)                                              | automatic (watched files)                                                      |
| tmux     | `source-file`; each theme sets the palette, styles, and status bar layout                                     | re-sources `tmux.conf` (so TPM plugins like continuum re-add themselves)       |
| neovim   | `lua/core/theme.lua`: layers set the colorscheme, plugin options, and highlight overrides                     | every running nvim, over its socket                                            |
| btop     | polka joins the layers into `config/themes/current.theme` (gitignored)                                          | `SIGUSR2`                                                                      |
| wayle    | `imports`; the pointers are in a gitignored `current-theme/` next to the config, since wayle won't expand `~` | automatic                                                                      |
| waybar   | `@import`, same gitignored `current-theme/`                                                                   | `SIGUSR2`                                                                      |
| hyprland | `common/theme.lua` passes each layer (a table in `hl.config()`'s shape) to `hl.config()`                      | `hyprctl reload`                                                               |
| fuzzel   | `include=`, same gitignored `current-theme/`                                                                                                    | n/a (reads its config on each launch)                                          |
| weechat  | WeeChat's own `/theme`: polka joins the layers into `config/themes/current.theme`                               | `/theme apply current` over the FIFO, or a headless WeeChat if none is running |

Apps that aren't installed, or that don't have the requested theme, are skipped.

### Without polka

Every app falls back to `onedark`, with its overrides where the app can tell whether polka is in use:

- **kitty, ghostty, tmux** load `onedark` first, so polka's layers win if they're there.
- **neovim, hyprland, wezterm** use this repo's `onedark` layers if polka's base layer doesn't exist.
- **fuzzel, waybar, wayle, btop** need the files to exist, so [`_scripts/default-themes.sh`](./_scripts/default-themes.sh) makes them. (wayle drops *every* import if one is missing.) Their setup scripts run it. It never changes ones that exist.
- **weechat**: `onedark`'s colors are the ones committed in its config.

The commit before any of this is tagged `pre-polka`.

### Adding to it

- **A tweak** (one color, in one part of one app): add the override file at the layer path above, containing only the keys you're changing, in the app's own syntax. Then `polka theme apply`.
- **A new theme**: add it to the `themes` list in [`polka/config/polka.json`](./polka/config/polka.json), add a `base` file for it to each app that should have it (apps without one are left alone), then `polka theme set <name>`.
- **A theme an app doesn't have**: a theme in [`polka/config/polka.json`](./polka/config/polka.json) can name a fallback. For example, tmux has no gruvbox-material theme, so `gruvbox-material` falls back to `gruvbox` there. `polka theme list` shows this as `tmux via gruvbox`.
- **A new themable app**: give it a `theme` section in its `dot.json` (copy a similar app's) and make its config include the pointers.

### Hosts

| Host                     | Status                                                                              |
| ------------------------ | ----------------------------------------------------------------------------------- |
| `rewgs-x1c11`            | Done and tested.                                                                    |
| `rewgs-arch`             | Not using polka yet. Its waybar is left as-is (unused since wayle).                 |
| `rewgs-x2100`            | Set up and working. Needs the `dots` to `config` migration (below).                 |
| `rewgs-2021-macbook-air` | Not started (see TODO).                                                             |

**Setting up a host** (first time, or after pulling a change to polka's config format). Setup installs the latest polka:

1. Pull these dotfiles. If the machine was set up before `dots` directories were renamed to `config`, run [`_migrations/dots-to-config.sh`](./_migrations/dots-to-config.sh) right away (configs are broken until you do), and use `--reinstall` in the next step. If `polka/src` is left behind, delete it once you've checked there's no work of your own in it.
2. Run [`polka/scripts/setup.sh`](./polka/scripts/setup.sh). It links polka's config to `~/.config/polka.json`, then installs the latest polka if it isn't installed. If an older one is, it says so and leaves it alone; add `--reinstall` to update it. This needs `git` and `go`. See [`polka/README.md`](./polka/README.md) for the install methods.
3. Run `polka theme set <theme>` the first time on a host; `polka theme apply` after that.
4. Restart any open nvim sessions. Sessions started before the theme setup don't know about the new colorscheme plugin.

If a host has no config of its own for an app, polka asks which host's config to use instead (as-is or as a copy). It remembers the answer in `~/.local/state/polka/hosts.json`.

**Still to do:** see [`_migrations/README.md`](./_migrations/README.md) for what each machine needs next.

### Known quirks

- **weechat** has no include mechanism, and it saves its config into the tracked `weechat/config/*.conf` files. Switching themes therefore shows up as changes to those files. On any theme but the one whose values are committed, they show as modified; don't commit those lines. See [`weechat/README.md`](./weechat/README.md#quirk-theme-switches-change-tracked-files) for which settings and how to commit around them.
- **tmux servers that ran the old onedark plugin** keep its legacy `status-bg`/`status-fg` options until they exit. The theme files reset both, so the first switch cleans them up.

## Symlinks in git

Only track a symlink if it's relative, stays inside this repo, and is the same on every machine (e.g. `hypr/config/<host>/common -> ../common`). Anything machine-specific, or anything that picks between variants (like "which theme is active"), is created by a setup script or by polka, and is gitignored.

## TODO:

- **Polka presets (next):** decide which presets `polka/config/polka.json` should have, including `default`.
- **WeeChat: copy its config instead of linking it** (on hold), so theme switches stop changing tracked files. See [`weechat/README.md`](./weechat/README.md#planned-copy-the-config-instead-of-linking-it) for the plan.
- **Update the other machines:** [`_migrations/README.md`](./_migrations/README.md) has the steps for each.
- **Theme the MacBook (`rewgs-2021-macbook-air`).** Roll out the theme layers for kitty, ghostty, wezterm, tmux, btop, and neovim, as on the Linux hosts. Also add the three apps that only run there:
    - **iTerm2:** a dynamic profile (`~/Library/Application Support/iTerm2/DynamicProfiles/`), generated from the `.itermcolors` files in [`iTerm`](./iTerm). The tweaks would go in a child profile ("Dynamic Profile Parent Name"). iTerm reloads dynamic profiles on its own.
    - **halloy:** TOML can't repeat keys, so it would use polka's `copy` strategy (the last layer that exists wins outright), plus a Gruvbox Material theme from the Halloy theme gallery.
    - **alacritty:** `import` the pointers; it already live-reloads.
    - **Check after the first pull:** the symlink cleanup stopped tracking some links that only exist on the Mac, so pulling deletes them there (they stay ignored afterwards):
        - **fish completions/functions** from OrbStack, broot, and fzf (`fish/completions/{docker,kubectl,orbctl}.fish`, `fish/functions/{br,fzf_key_bindings}.fish`). They come back when each tool reinstalls them: OrbStack on launch, `broot --install`, and fzf's install script.
        - **`hammerspoon/config/Spoons`** (a link to `~/src/Spoons/Spoons`). It was judged redundant because `init.lua` already adds `~/src/Spoons/Spoons` to `package.path`, but that was based on a comment in `hammerspoon/setup.sh` and never tested on the Mac. Check that the spoons still load (e.g. window halves/thirds). If they don't, recreate the link: `ln -s ~/src/Spoons/Spoons ~/dotfiles/hammerspoon/config/Spoons`.
- `rewgs-x2100`: `tmux/config/rewgs-x2100/tpm.conf` declares `set -g @plugins 'fmount/tmux-layout'` (plural `@plugins`), so TPM probably never loads that plugin. Fix it if the plugin is wanted.
- **Undecided: switching themes from fuzzel with `the<TAB>gr<ENTER>`.**
    - **Today:** `the<ENTER>gr<ENTER>` works once the `theme` entry is fuzzel's top result for "the". Inside the theme menu, `gr<TAB>` already works.
    - **Why Tab doesn't open the menu:** fuzzel's Tab (`execute-or-next`) only runs an entry when exactly one matches. With `match-mode=fuzzy` (typo-tolerant), "the" matches dozens of apps, so Tab just moves down the list.
    - **The fix, if wanted:** make Tab run the top match in every host's fuzzel config: `[key-bindings]` `execute=Return KP_Enter Control+y Tab` and `execute-or-next=none`. The cost is that Tab stops moving down the list (Down and Ctrl+n still do).
    - **Related:** the launcher-settings ideas in polka's README (Roadmap → "Undecided: launcher settings").
- Share environment variables, aliases, etc between shells. Sources:
    - https://unix.stackexchange.com/questions/3428/share-aliases-and-path-setting-between-zsh-and-bash
    - https://stackoverflow.com/questions/34565843/how-can-zsh-and-normal-shell-share-environment-variables-and-aliases-without-cop
- Update setup script to match new style:
    - hyprland

## Machines

**`rewgs-arch`:** Arch desktop

**`rewgs-x1c11`:** Lenovo Thinkpad X1 Carbon Gen 11

**`rewgs-x2100`:** A modified Lenovo Thinkpad X201s by [`xyte.ch`](https://www.xyte.ch/shop/x2100-pricing/)

**`rewgs-2021-macbook-air`:** Apple M1 MacBook Air
