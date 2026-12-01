-- Applies the theme layers that `polka theme` points at (see ../../../dot.json).
--
-- Layers are Lua files under ~/.local/state/polka/theme/nvim/, applied in order
-- (base, common, host); later layers win. A missing or empty layer is skipped.
-- See lua/themes/onedark.lua for the layer format.
--
-- Without polka (no base layer), onedark and its overrides from this repo are used instead,
-- unless the machine's own config already picked a colorscheme.
--
-- `polka theme` calls M.apply() in every running nvim to switch live.
local M = {}

local dir = vim.fn.expand("~/.local/state/polka/theme/nvim/")
local layer_names = { "base.lua", "common.lua", "host.lua" }

local function layer_paths()
	if vim.uv.fs_stat(dir .. "base.lua") then
		return vim.tbl_map(function(name)
			return dir .. name
		end, layer_names)
	end
	-- lazy.nvim sets habamax while it installs missing plugins; that's not the machine's choice.
	if vim.g.colors_name and vim.g.colors_name ~= "habamax" then
		return {}
	end
	local lua = vim.fn.stdpath("config") .. "/lua/"
	return {
		lua .. "themes/onedark.lua",
		lua .. "themes/overrides/onedark.lua",
		lua .. "plugins/machine/themes/overrides/onedark.lua",
	}
end

local function load_layers()
	local layers = {}
	for _, path in ipairs(layer_paths()) do
		if vim.uv.fs_stat(path) then
			local ok, layer = pcall(dofile, path)
			if not ok then
				vim.notify("theme layer " .. path .. ": " .. layer, vim.log.levels.ERROR)
			elseif type(layer) == "table" then
				table.insert(layers, layer)
			end
		end
	end
	return layers
end

-- Returns true if a theme was applied.
function M.apply()
	local layers = load_layers()
	local base = layers[1]
	if not base or not base.colorscheme then
		return false
	end

	local opts = {}
	local highlights = {}
	for _, layer in ipairs(layers) do
		opts = vim.tbl_deep_extend("force", opts, layer.opts or {})
		for group, spec in pairs(layer.highlights or {}) do
			highlights[group] = spec
		end
	end

	if base.setup then
		base.setup(opts)
	end
	vim.cmd.colorscheme(base.colorscheme)
	for group, spec in pairs(highlights) do
		vim.api.nvim_set_hl(0, group, spec)
	end
	return true
end

return M
