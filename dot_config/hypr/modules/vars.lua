return {
	config_dir = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr",
	terminal = "ghostty",
	fileManager = "luciole",
	browser = "helium-browser",
	mainMod = "ALT",
	anim_speed = 0.15,
}
