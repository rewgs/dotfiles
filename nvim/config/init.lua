-- local hostname = vim.fn.hostname()
-- local core = hostname .. "." .. "core"
-- local lazy = hostname .. "." .. "lazy"
-- require(core)
-- require(lazy)

-- Force use of zig compiler on Windows
-- local uname = vim.loop.os_uname()
-- if uname.sysname:find 'Windows' and uname.release:find 'Microsoft' then
--     require ('nvim-treesitter.install').compilers = { 'zig' }
-- end


require("core")
require("plugins.lazy")

-- Applies the theme: polka's, if it's used, otherwise onedark. No-op without polka on hosts
-- whose machines/<host>/theme.lua sets the colorscheme instead.
require("core.theme").apply()

-- Uses clang and zig on Windows
if vim.loop.os_uname().version:match("Windows") then
    require('nvim-treesitter.install').compilers = { 'clang', 'zig' }
end