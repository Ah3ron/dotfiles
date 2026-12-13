local vars = require("modules/vars")
local m = vars.mainMod
local ipc = "noctalia msg "

local bind = hl.bind
local dsp = hl.dsp

local function dir_binds(mod, handler)
	for _, dir in ipairs({ "left", "right", "up", "down" }) do
		bind(mod .. dir, handler(dir))
	end
end

local function step(delta)
	return {
		left = { -delta, 0 },
		right = { delta, 0 },
		up = { 0, -delta },
		down = { 0, delta },
	}
end

local function ipc_cmd(cmd)
	return dsp.exec_cmd(ipc .. cmd)
end

local function panel_toggle(key, panel, opts)
	bind(m .. " + " .. key, ipc_cmd("panel-toggle " .. panel), opts)
end

local step20 = step(20)

-- 1. Applications
bind(m .. " + Return", dsp.exec_cmd("ghostty +new-window"), { description = "Terminal" })
bind(m .. " + E", dsp.exec_cmd(vars.fileManager, { float = true, move = { 70, 40 } }), { description = "File manager" })

-- 2. Windows
bind(m .. " + Q", dsp.window.close(), { description = "Close window" })
bind(m .. " + P", dsp.window.pseudo(), { description = "Toggle pseudotiling" })
bind(m .. " + C", dsp.layout("center"), { description = "Center column" })
bind(m .. " + F", dsp.layout("colresize 1.0"), { description = "Maximize column" })
bind(m .. " + SHIFT + F", dsp.window.fullscreen(), { description = "Toggle full-screen on the focused window" })
bind(m .. " + CTRL + F", dsp.layout("fit expand"), { description = "Expand column to available width" })
bind(m .. " + V", dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
bind(m .. " + apostrophe", dsp.focus({ window = "floating" }), { description = "Focus floating window" })
bind(m .. " + semicolon", dsp.focus({ window = "tiled" }), { description = "Focus tiled window" })

-- 3. Scrolling layout
-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
bind(m .. " + period", dsp.layout("move +col"), { description = "Scroll layout forward" })
bind(m .. " + SHIFT + period", dsp.layout("move -col"), { description = "Scroll layout backward" })
bind(m .. " + comma", dsp.layout("swapcol l"), { description = "Swap column left" })
bind(m .. " + SHIFT + comma", dsp.layout("swapcol r"), { description = "Swap column right" })

-- 4. Focus
local scroll_dir = { left = "l", right = "r", up = "u", down = "d" }
dir_binds(m .. " + ", function(dir)
	return dsp.layout("focus " .. scroll_dir[dir]), { description = "Focus " .. dir }
end)

-- 5. Move windows and columns (niri core)
bind(m .. " + CTRL + left", dsp.layout("swapcol l"), { description = "Move column left" })
bind(m .. " + CTRL + right", dsp.layout("swapcol r"), { description = "Move column right" })
bind(m .. " + CTRL + up", dsp.layout("promote"), { description = "Promote window to own column" })
bind(m .. " + CTRL + down", dsp.layout("consume"), { description = "Consume window into previous column" })

bind(m .. " + bracketleft", dsp.layout("consume_or_expel prev"), { description = "Window to previous column" })
bind(m .. " + bracketright", dsp.layout("consume_or_expel next"), { description = "Window to next column" })

dir_binds(m .. " + CTRL + SHIFT + ", function(dir)
	return dsp.window.move({ x = step20[dir][1], y = step20[dir][2], relative = true }),
		{ description = "Nudge window " .. dir }
end)

-- 6. Resize
bind(m .. " + Minus", dsp.layout("colresize -0.1"), { description = "Shrink column 10%" })
bind(m .. " + Equal", dsp.layout("colresize +0.1"), { description = "Grow column 10%" })
bind(m .. " + R", dsp.layout("colresize +conf"), { description = "Next column width preset" })
bind(m .. " + SHIFT + R", dsp.layout("colresize -conf"), { description = "Prev column width preset" })

-- 7. Workspaces
for i = 1, 10 do
	local key = i % 10
	bind(m .. " + " .. key, dsp.focus({ workspace = i }), { description = "Workspace " .. i })
end

for i = 1, 10 do
	local key = i % 10
	bind(
		m .. " + SHIFT + " .. key,
		dsp.window.move({ workspace = i, follow = false }),
		{ description = "Move to workspace " .. i }
	)
end

-- bind(m .. " + grave", dsp.workspace.toggle_special("magic"))
-- bind(m .. " + SHIFT + grave", dsp.window.move({ workspace = "special:magic" }))
bind(m .. " + grave", function()
	hl.dispatch(dsp.workspace.toggle_special("minimize"))
	hl.dispatch(dsp.window.move({ workspace = "+0" }))
	hl.dispatch(dsp.workspace.toggle_special("minimize"))
	hl.dispatch(dsp.window.move({ workspace = "special:minimize" }))
	hl.dispatch(dsp.workspace.toggle_special("minimize"))
end, { description = "Minimize window" })

bind(m .. " + mouse_down", dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
bind(m .. " + mouse_up", dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })

-- 8. Noctalia
panel_toggle("M", "session", { description = "Session menu" })
panel_toggle("SHIFT + C", "oldirtty/color_picker:panel", { description = "Color picker" })
panel_toggle("B", "clipboard", { description = "Clipboard" })
panel_toggle("space", "launcher", { description = "Launcher" })
panel_toggle("slash", "kenn/keybind-cheatsheet:cheatsheet", { description = "Keybind cheatsheet" })
-- Wallpaper Deck picker (ALT + W)
panel_toggle("W", "ishan0121/wallpaper-deck:picker", { description = "Wallpaper picker" })
bind(m .. " + I", ipc_cmd("settings-toggle"), { description = "Settings" })

-- 9. Utilities
bind(m .. " + G", dsp.exec_cmd(vars.config_dir .. "/scripts/google-lens.sh"), { description = "Google Lens" })
bind(m .. " + S", ipc_cmd("screenshot-fullscreen"), { description = "Screenshot fullscreen" })
bind(m .. " + SHIFT + S", ipc_cmd("screenshot-region"), { description = "Screenshot region" })
bind(m .. " + L", ipc_cmd("session lock"), { description = "Lock screen" })
bind("ALT + Tab", ipc_cmd("window-switcher"), { description = "Window switcher" })
bind(m .. " + A", ipc_cmd("annotate"), { description = "Annotate screen" })

-- 10. Media
bind("XF86AudioRaiseVolume", ipc_cmd("volume-up 3"), { locked = true, repeating = true, description = "Volume up" })
bind("XF86AudioLowerVolume", ipc_cmd("volume-down 3"), { locked = true, repeating = true, description = "Volume down" })
bind("XF86AudioMute", ipc_cmd("volume-mute"), { locked = true, description = "Mute audio" })
bind("XF86AudioNext", dsp.exec_cmd("playerctl next"), { locked = true, description = "Next track" })
bind("XF86AudioPause", dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play or pause" })
bind("XF86AudioPlay", dsp.exec_cmd("playerctl play-pause"), { locked = true, description = "Play or pause" })
bind("XF86AudioPrev", dsp.exec_cmd("playerctl previous"), { locked = true, description = "Previous track" })

-- 11. Brightness
bind(
	"XF86MonBrightnessUp",
	ipc_cmd("brightness-up current 5"),
	{ locked = true, repeating = true, description = "Brightness up" }
)
bind(
	"XF86MonBrightnessDown",
	ipc_cmd("brightness-down current 5"),
	{ locked = true, repeating = true, description = "Brightness down" }
)

-- 12. Mouse
bind(m .. " + mouse:272", dsp.window.drag(), { mouse = true, description = "Drag window" })
bind(m .. " + mouse:273", dsp.window.resize(), { mouse = true, description = "Resize window" })
