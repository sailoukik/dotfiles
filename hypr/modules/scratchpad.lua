-------------------------
-- BIFROST SCRATCHPAD (Super + `)
-------------------------
-- A drop-down terminal that keeps running while hidden. Hyprland starts it the
-- first time the special workspace opens, and again if the shell was closed.
hl.workspace_rule({ workspace = "special:bifrost", on_created_empty = "kitty --class bifrost" })

hl.window_rule({
	name = "bifrost-scratchpad",
	match = { class = "^(bifrost)$" },
	float = true,
	size = "monitor_w*0.7 monitor_h*0.55",
	move = "monitor_w*0.15 64", -- just below the bar
	animation = "slide top",
	-- Rainbow bridge: red, gold, green, cyan, blue, violet
	border_color = "rgb(FF5555) rgb(FFD700) rgb(50FA7B) rgb(00F0FF) rgb(3D7BFF) rgb(9B51E0) 45deg",
	border_size = 3,
})

hl.bind("SUPER + grave", hl.dsp.workspace.toggle_special("bifrost"), { description = "Apps: Drop-down terminal" })
