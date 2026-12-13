require("modules/monitor")
require("modules/autostart")
require("modules/env")
require("modules/input")
require("modules/appearance")
require("modules/cursor")
require("modules/binds")
require("modules/rules")
require("modules/workspaces")

-- For Noctalia Color templates
require("noctalia").apply_theme()

hl.config({
	general = {
		col = {
			inactive_border = require("noctalia").colors.secondary,
		},
	},
})
