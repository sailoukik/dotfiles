-------------------------
-- NINE REALMS: every workspace has its own border colors and glow
-------------------------
-- Event driven: colors are set once on each switch, nothing runs in between.
local realms = {
	{ "FFD700", "00F0FF", "1A365D", "9B51E0", glow = "00E5FF" }, -- 1 Asgard: gold and lightning
	{ "7ED957", "FFD700", "2E7D4F", "8FD3FF", glow = "7ED957" }, -- 2 Midgard: earth and sky
	{ "00F0FF", "FFFFFF", "3D7BFF", "00F0FF", glow = "3D9BFF" }, -- 3 Thrudheim: Thor's own storm
	{ "FFE9A8", "FFFFFF", "F5B7E8", "C9B6FF", glow = "FFE9C8" }, -- 4 Alfheim: light
	{ "2EE6A6", "B6F09C", "0F766E", "FFD700", glow = "2EE6A6" }, -- 5 Vanaheim: living forest
	{ "FF5A1F", "FFC247", "8B1A1A", "FF8C2B", glow = "FF5A1F" }, -- 6 Muspelheim: fire
	{ "E0A458", "FFD27A", "7A4A1E", "B87333", glow = "E0A458" }, -- 7 Nidavellir: dwarven bronze
	{ "BFE9FF", "FFFFFF", "5B8DB8", "7FC8F8", glow = "9ADCFF" }, -- 8 Jotunheim: glacier
	{ "8FE3E0", "D8F6F5", "3B6E7A", "A8C5D6", glow = "8FE3E0" }, -- 9 Niflheim: mist
	{ "7CFFB2", "9B51E0", "1F1433", "4B2A7A", glow = "6BFF9E" }, -- 10 Helheim: ghost light
}

-- Also called by power_mode.sh. Ragnarok sets thor_alert while borders are red.
function thor_realm_apply()
	local ws = hl.get_active_workspace()
	local realm = ws and realms[ws.id]
	if not realm or thor_alert then return end
	local colors = {}
	for i = 1, 4 do colors[i] = "0xFF" .. realm[i] end
	hl.config({
		general = { col = { active_border = { colors = colors, angle = 45 } } },
		decoration = { shadow = { color = "0x88" .. realm.glow } },
	})
end

hl.on("workspace.active", thor_realm_apply)
