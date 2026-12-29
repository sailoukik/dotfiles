-------------------------
-- FEATS OF THOR (Super + G)
-------------------------
-- Rules and progress live in scripts/feats.py. Throws and revived apps are noted
-- where they happen; commits, screenshots and days are looked up twice an hour.
local scripts = os.getenv("HOME") .. "/.config/hypr/scripts/"

hl.timer(function()
	if not thor_idle then hl.exec_cmd("nice -n 19 " .. scripts .. "feats.py check") end
end, { timeout = 30 * 60 * 1000, type = "repeat" })
hl.on("hyprland.start", function() hl.exec_cmd("sleep 60; nice -n 19 " .. scripts .. "feats.py check") end)

-- All ten realms in one session
local seen, count = {}, 0
hl.on("workspace.active", function()
	local ws = hl.get_active_workspace()
	if count >= 10 or not ws or ws.id < 1 or ws.id > 10 or seen[ws.id] then return end
	seen[ws.id], count = true, count + 1
	if count == 10 then hl.exec_cmd(scripts .. "feats.py note realms") end
end)

hl.bind("SUPER + G", hl.dsp.exec_cmd(scripts .. "overlay.sh feats"), { description = "Thor: Feats of Thor" })
hl.layer_rule({ name = "thor-feats", match = { namespace = "thor-feats" }, blur = true, ignore_alpha = 0.3 })
hl.layer_rule({ name = "thor-feat", match = { namespace = "thor-feat" }, no_anim = true })
