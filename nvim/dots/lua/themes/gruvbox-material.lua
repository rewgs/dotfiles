-- gruvbox-material (dark, hard contrast, material foreground), via sainnhe/gruvbox-material.
-- Layer format: see themes/onedark.lua.
return {
	colorscheme = "gruvbox-material",

	-- gruvbox-material is configured through vim.g.gruvbox_material_<key>.
	setup = function(opts)
		for k, v in pairs(opts) do
			vim.g["gruvbox_material_" .. k] = v
		end
	end,

	opts = {
		background = "hard",
		foreground = "material",
		ui_contrast = "high",
		enable_italic = 0,
		disable_italic_comment = 1,
		dim_inactive_windows = 1,
		transparent_background = 0,
	},

	highlights = {},
}
