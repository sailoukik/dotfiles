-------------------------
-- AUTOSTART
-------------------------
hl.on("hyprland.start", function()
	-- Quickshell handles interactive Thor Mjolnir notifications
	hl.exec_cmd("swww-daemon")
	hl.exec_cmd("$HOME/.config/hypr/scripts/storm_wallpaper.sh watch") -- Wallpaper follows the time of day
	hl.exec_cmd("hypridle -c $HOME/.local/src/Brain_Shell/src/config/hypridle.conf")
	hl.exec_cmd("quickshell -c $HOME/.local/src/Brain_Shell/.")
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
	hl.exec_cmd("wl-paste --type text --watch cliphist store")
	hl.exec_cmd("wl-paste --type image --watch cliphist store")
	hl.exec_cmd("udiskie")
	hl.exec_cmd("$HOME/.config/hypr/scripts/uru_borders.sh load") -- Metal window frames
	hl.exec_cmd("$HOME/.config/hypr/scripts/power_mode.sh watch") -- Odin's Sleep on battery
	hl.exec_cmd("$HOME/.config/hypr/scripts/power_key.sh") -- Power key opens the Mjolnir menu
	hl.exec_cmd("$HOME/.config/hypr/scripts/ragnarok.sh watch") -- Low battery and heat alerts
	hl.exec_cmd("$HOME/.config/hypr/scripts/thor_keys.py watch") -- Womier K87 lights follow the realms
	hl.exec_cmd("$HOME/.config/hypr/scripts/thor_cover.py") -- Album covers on the K87 screen
end)

-- A reload restores full effects, so put the current power mode back
hl.on("config.reloaded", function()
	hl.exec_cmd("$HOME/.config/hypr/scripts/power_mode.sh reapply")
end)
