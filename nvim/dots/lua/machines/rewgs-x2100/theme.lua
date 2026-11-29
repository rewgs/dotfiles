-- Both colorschemes are installed; core/theme.lua picks one at startup from the
-- layers `polka theme` points at. lazy.nvim loads each on first use.
return {
	{ "olimorris/onedarkpro.nvim", lazy = true },
	{ "sainnhe/gruvbox-material", lazy = true },
}
