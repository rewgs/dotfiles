-- Tweaks to onedark on this host. Same shape as ../../../common/themes/settings/onedark.lua.
local color = require("common.themes.color")
local p = require("common.themes.atom-one").configurations.dark.palettes.default

return {
	group = {
		groupbar = {
			-- Transparent tabs; the active one is marked by its blue title instead.
			col = {
				active = color.rgba("#404452", 0),
				inactive = color.rgba(p.bg_d, 0),
			},
			text_color = color.rgb(p.blue),
		},
	},
}
