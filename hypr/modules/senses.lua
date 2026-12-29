-------------------------
-- WINDOW SOUNDS AND HAMMER THROW
-------------------------
local hypr = os.getenv("HOME") .. "/.config/hypr/"
local last = {}

-- At most one of each sound per second, and silent in Worthy Mode
local function play(name, volume)
	local now = os.time()
	if thor_mode == "worthy" or last[name] == now then return end
	last[name] = now
	hl.exec_cmd("pw-play --volume " .. volume .. " " .. hypr .. "sounds/" .. name .. ".wav")
end

-- Kitty has its own thunder strike when it opens
hl.on("window.open", function(window)
	if window.class ~= "kitty" then play("uru_clang", 0.35) end
end)
hl.on("window.close", function() play("storm_fade", 0.4) end)

-- Super + Alt + number throws the window to that workspace like Mjolnir
for i = 1, 10 do
	hl.bind("SUPER + ALT + " .. (i % 10), function()
		if not hl.get_active_window() then return end
		play("hammer_throw", 0.6)
		hl.dispatch(hl.dsp.window.move({ workspace = i }))
		hl.exec_cmd(hypr .. "scripts/feats.py note throw")
		if thor_mode ~= "worthy" then hl.exec_cmd("sleep 0.3; " .. hypr .. "scripts/thunder_flash.sh") end
	end, { description = "Realms: Throw window to a realm" })
end
