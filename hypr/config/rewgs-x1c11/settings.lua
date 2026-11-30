hl.config({
	ecosystem = {
		no_update_news = true,
	},
})

hl.config({
	general = {
		-- gaps_in = 5,
		-- gaps_out = 10,
		-- border_size = 3,

		gaps_in = 4,
		gaps_out = 8,
		border_size = 2,

		layout = "dwindle",
		-- layout = "master",
	},
})

hl.config({
	group = {
		auto_group = false,
		insert_after_current = true,
		focus_removed_window = true,

		groupbar = {
			enabled = true,
			stacked = false,

			indicator_gap = 0,
			indicator_height = 0,

			keep_upper_gap = false,

			font_family = "FiraCode Nerd Font Retina",
			font_size = 12,
			-- height = 20,
			height = 16,

			gradients = true,
			scrolling = false,
			text_offset = 0,

			render_titles = true,

			font_weight_active = "bold",
			font_weight_inactive = "normal",
		},
	},
})

hl.config({
	misc = {
		-- background_color = theme.rgb(p.bg0),
		-- background_color = theme.rgb(p.bg_d),

		disable_hyprland_logo = true,
		disable_splash_rendering = true,
	},
})

-- Colors come from the theme layers chosen with `polka theme`; see
-- common/theme.lua. Kept last so the theme wins over anything above.
require("common.theme")
