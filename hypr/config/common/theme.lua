-- Applies the theme layers that `polka theme` points at (see ../../dot.json).
--
-- Each layer is a Lua file returning a table in the shape hl.config() takes
-- (see themes/settings/onedark.lua). Layers are applied in order (base,
-- common, host) with hl.config(), so later layers win key by key. A missing or
-- empty layer is skipped.
--
-- Without polka (no base layer), onedark and its overrides from this repo are used instead.
local home = os.getenv("HOME")
local dir = home .. "/.local/state/polka/theme/hyprland/"
local config = (os.getenv("XDG_CONFIG_HOME") or (home .. "/.config")) .. "/hypr/"

local function readable(path)
	local f = io.open(path, "r")
	if f then
		f:close()
	end
	return f ~= nil
end

local layers = { dir .. "base.lua", dir .. "common.lua", dir .. "host.lua" }
if not readable(layers[1]) then
	layers = {
		config .. "common/themes/settings/onedark.lua",
		config .. "common/themes/overrides/onedark.lua",
		config .. "themes/overrides/onedark.lua",
	}
end

for _, path in ipairs(layers) do
	if readable(path) then
		local layer = dofile(path)
		if type(layer) == "table" then
			hl.config(layer)
		end
	end
end
