-- Tweaks to gruvbox-material on this host. Same shape as ../../../common/themes/settings/gruvbox-material.lua.
local color = require("common.themes.color")
local bg = require("common.themes.gruvbox-material").configurations.dark.palettes.hard

return {
	misc = {
		background_color = color.rgb(bg.bg0),
	},
}
