-- gruvbox-material (dark, hard contrast, material foreground): Hyprland's own
-- color settings, in the same shape hl.config() takes. See onedark.lua.
local color = require("common.themes.color")
local gm = require("common.themes.gruvbox-material").configurations.dark
local bg = gm.palettes.hard
local fg = gm.global.foregrounds.material

return {
	general = {
		col = {
			active_border = color.rgb(fg.blue),
			inactive_border = color.rgba("#000000", 0),
		},
	},
	group = {
		col = {
			border_active = color.rgb(fg.blue),
			border_inactive = color.rgba("#000000", 0),
		},
		groupbar = {
			col = {
				active = color.rgb(bg.bg3),
				inactive = color.rgb(bg.bg1),
			},
			text_color = color.rgb(fg.fg0),
			text_color_inactive = color.rgb(fg.fg1),
		},
	},
}
