-- Applies the theme layers that `polka theme` points at (see ../../dot.json).
--
-- Each layer is a Lua file returning a table of WezTerm config keys, e.g.
-- `return { colors = { background = "#000000" } }`. Layers are applied in order
-- (base, common, host), so later layers win. Nested tables (like `colors`) are
-- merged key by key; lists (like `colors.ansi`) are replaced whole.
local wezterm = require("wezterm")

local module = {}

local dir = wezterm.home_dir .. "/.local/state/polka/theme/wezterm/"
local layers = { "base.lua", "common.lua", "host.lua" }

local function is_list(t)
	return type(t) == "table" and t[1] ~= nil
end

local function merge(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" and not is_list(v) and type(dst[k]) == "table" then
			merge(dst[k], v)
		elseif type(v) == "table" and not is_list(v) then
			dst[k] = merge({}, v)
		else
			dst[k] = v
		end
	end
	return dst
end

function module.apply_to_config(config)
	local result = {}
	for _, name in ipairs(layers) do
		local path = dir .. name
		local f = io.open(path, "r")
		if f then
			f:close()
			-- An empty layer file returns nothing.
			local ok, layer = pcall(dofile, path)
			if ok and type(layer) == "table" then
				merge(result, layer)
			elseif not ok then
				wezterm.log_error("theme layer " .. path .. ": " .. tostring(layer))
			end
			-- Reload when `polka theme` repoints this layer.
			wezterm.add_to_config_reload_watch_list(path)
		end
	end
	for k, v in pairs(result) do
		config[k] = v
	end
end

return module
