-- onedark: Hyprland's own color settings, in the same shape hl.config() takes.
--
-- Theme layers (this file, plus optional overrides) are applied in order with
-- hl.config(), so a later layer only needs the keys it changes. See
-- ../../theme.lua.
local color = require("common.themes.color")
local p = require("common.themes.atom-one").configurations.dark.palettes.default

return {
	general = {
		col = {
			active_border = color.rgb(p.blue),
			inactive_border = color.rgba("#000000", 0),
		},
	},
	group = {
		col = {
			border_active = color.rgb(p.blue),
			border_inactive = color.rgba("#000000", 0),
		},
		groupbar = {
			col = {
				active = color.rgb(p.bg2),
				inactive = color.rgb(p.bg_d),
			},
			text_color = color.rgb(p.fg),
			text_color_inactive = color.rgb(p.fg),
		},
	},
}
