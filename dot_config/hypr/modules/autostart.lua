local vars = require("modules/vars")
local exec = hl.exec_cmd

hl.on("hyprland.start", function()
	exec("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
	-- Secret Service (org.freedesktop.secrets) для хранения кредов (spotifast и т.п.)
	exec("ksecretd")
	-- exec("systemctl --user start hyprpolkitagent")
	exec("xrdb ~/.Xresources")
	exec(vars.config_dir .. "/scripts/portal.sh")
	-- exec("wl-paste -t text -w xclip -selection clipboard")

	exec("noctalia")
	exec(vars.terminal .. " +new-window", { workspace = "1 silent" })
	exec(vars.browser, { workspace = "2 silent" })
end)
