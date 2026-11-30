-- local wezterm = require('wezterm')
local module = {}

local theme = require("common.theme")

function module.apply_to_config(config)
	-- basics
	config.front_end = "OpenGL"

	-- colors: see common/theme.lua
	theme.apply_to_config(config)

	-- tab bar
	config.enable_tab_bar = true
	config.hide_tab_bar_if_only_one_tab = true
	config.show_tab_index_in_tab_bar = false
	config.tab_and_split_indices_are_zero_based = true
	config.use_fancy_tab_bar = true

	-- config.window_background_opacity = 0.8
end

return module
