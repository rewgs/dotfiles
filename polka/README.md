# polka

Config for [polka](https://github.com/rewgs/polka), my dotfiles manager. [`setup.sh`](./setup.sh) symlinks `dots/` to `~/.config/polka`, where polka reads [`config.json`](./dots/config.json).

- **`themes`**: the themes `polka theme` offers, in the order `toggle` and the theme menu use. An app has a theme if its base theme file exists (see the `theme` section of each app's `dot.json`); if it has neither the theme nor its `fallback`, it's left alone. A fallback doesn't need to be listed itself: `gruvbox` (only tmux has it) isn't offered on its own.
- **`dotfiles`**: where these dotfiles are, for when `$DOTFILES` isn't set (e.g. when polka runs from an app launcher).

See [Themes](../README.md#themes) in the main README.
