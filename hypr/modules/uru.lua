-------------------------
-- URU FORGE BORDERS (imgborders plugin)
-------------------------
-- scripts/uru_borders.sh builds and loads the plugin. Without it, windows keep
-- the normal Thor borders. Never unload it in a running session: loading it
-- again afterwards crashes Hyprland. An empty image turns it off instead.
local function loaded()
	for _, plugin in pairs(hl.get_loaded_plugins()) do
		if plugin.name == "imgborders" then return true end
	end
	return false
end

if loaded() then
	hl.config({
		plugin = {
			imgborders = {
				image = thor_mode == "worthy" and "" or os.getenv("HOME") .. "/.config/hypr/assets/uru_frame.png",
				sizes = 56,
				insets = 36,
				scale = 0.5,
				smooth = true,
				blur = false,
			},
		},
	})
end
