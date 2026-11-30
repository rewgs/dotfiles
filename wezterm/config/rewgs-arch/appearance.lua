-- local wezterm = require('wezterm')
local module = {}

local theme = require("common.theme")

-- The `config.window_frame` table configures the fancy tab bar
-- See: https://wezfurlong.org/wezterm/config/appearance.html?h=fancy#native-fancy-tab-bar-appearance
local window_frame = {
	font_size = 10,
	-- active_titlebar_bg = user_scheme.black,
	-- inactive_titlebar_bg = user_scheme.black,
}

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
	config.window_frame = window_frame

	-- config.window_background_opacity = 0.8
end

return module
