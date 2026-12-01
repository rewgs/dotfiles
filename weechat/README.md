# weechat

`config/` is symlinked to `~/.config/weechat` by [`setup.py`](./scripts/setup.py).

## Themes

Themes use WeeChat's own `/theme` command. The theme files are in [`config/themes/`](./config/themes/), WeeChat's themes folder, so `/theme list` shows them. `polka theme` joins the theme's layers into `config/themes/current.theme` (gitignored). It then runs [`theme-apply.sh`](./scripts/theme-apply.sh), which sends `/theme apply current` and `/save` to every running WeeChat through its FIFO, or uses a headless WeeChat if none is running. See [Themes](../README.md#themes) in the main README for how layers work.

WeeChat only takes xterm-256 color numbers, not hex, so each theme lists the nearest index to its palette's hex. Named colors (`red`, `cyan`, ...) aren't set by themes; they follow the terminal's theme.

## Quirk: theme switches change tracked files

WeeChat has no include mechanism, so there's nowhere to load colors from except its own config files. `/theme apply` writes the theme's values into those files, which are tracked in git:

| File | Theme-controlled settings |
| --- | --- |
| `config/weechat.conf` | `weechat.color.*` (the ones in the theme files), the `status`/`title` bar colors, `weechat.look.theme` |
| `config/irc.conf` | `irc.color.reason_quit`, `topic_new`, `topic_old`, `list_buffer_line_selected_bg` |
| `config/buflist.conf` | `buflist.format.buffer_current` (its background color) |

The committed values are **onedark's**, so that's what WeeChat uses without polka. On onedark, these files have no theme changes; on any other theme, they show as modified. That's expected, and not something to commit.

When committing other WeeChat changes:

- **Stage selectively**, leaving the theme lines out: `git add -p weechat/config/`.
- **Or switch to onedark first** (`polka theme set onedark`), so the theme values match what's committed, then commit as usual.
- **Don't `git checkout` these files to clean them up while WeeChat is running.** WeeChat saves its in-memory settings on exit (`save_config_on_exit = on`), so the theme values come right back. If WeeChat isn't running, discarding them is fine; the next `polka theme apply` writes them again.

Unrelated to themes: WeeChat also writes newly added default options into these files whenever it saves (e.g. after an upgrade). Those changes are fine to commit.

## Planned: copy the config instead of linking it

On hold. It would end the quirk above: `~/.config/weechat` becomes a real directory holding copies of the `.conf` files, so theme switches never touch tracked files. The design and what's left to decide are in [polka's README](https://github.com/rewgs/polka#readme) (Roadmap, "Copied (not linked) configs").

Moving a machine over would take a one-time script, run with WeeChat closed (it should refuse otherwise):

- Replace the `~/.config/weechat` link with a real directory, with `themes/` still a link to this repo.
- Copy the current `.conf` files there, as they are (active theme included). The repo's versions go back to onedark's colors.
- Move `sec.conf`, logs, and other untracked files there, without overwriting anything. They then no longer sit in a public repo's directory with only `.gitignore` keeping them out.
- Change `scripts/setup.py` and `dot.json` to match, add a step to [`_migrations/README.md`](../_migrations/README.md), and rehearse it in a sandbox from each machine's starting point.

What WeeChat 4.10.5 does, tested in a sandbox with these files:

| Test | Result |
| --- | --- |
| Load, then `/save`, with no changes | Every file comes back identical, so a difference is a real change. |
| A `.conf` with only some settings in it | Works. WeeChat fills in the rest with defaults when it saves. |
| A symlinked `.conf` | It writes through the link and keeps the link. |
| `weechat.look.save_config_on_exit` off | Nothing is written on quit, but every change then needs a `/save`. |
| `/theme apply` at startup (`weechat.startup.command_after_plugins`) | `weechat.conf` still changes. |
