-- Cursor theme derived from Noctalia theme (written to .cursor-theme by
-- user-templates.toml hypr_cursor template). At config load: read the file and
-- set env vars so freshly spawned apps inherit the correct cursor theme.
-- Live updates are applied by the template post_hook (scripts/cursor-set.sh).

local vars = require("modules/vars")

local theme_file = vars.config_dir .. "/.cursor-theme"
local default_theme = "catppuccin-mocha-yellow-cursors"
local size = "24"

local theme = default_theme
local f = io.open(theme_file, "r")
if f then
	local t = f:read("*l")
	f:close()
	if t and t:match("%S") then
		theme = t:gsub("%s+$", "")
	end
end

local env = hl.env

env("HYPRCURSOR_THEME", theme)
env("XCURSOR_THEME", theme)
env("HYPRCURSOR_SIZE", size)
env("XCURSOR_SIZE", size)

hl.config({
	cursor = {
		inactive_timeout = 1,
	},
})
