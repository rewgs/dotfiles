-- Applies the theme layers that `polka theme` points at (see ../../dot.json).
--
-- Each layer is a Lua file returning a table in the shape hl.config() takes
-- (see themes/settings/onedark.lua). Layers are applied in order (base,
-- common, host) with hl.config(), so later layers win key by key. A missing or
-- empty layer is skipped.
local dir = os.getenv("HOME") .. "/.local/state/polka/theme/hyprland/"

for _, name in ipairs({ "base.lua", "common.lua", "host.lua" }) do
	local path = dir .. name
	local f = io.open(path, "r")
	if f then
		f:close()
		local layer = dofile(path)
		if type(layer) == "table" then
			hl.config(layer)
		end
	end
end
