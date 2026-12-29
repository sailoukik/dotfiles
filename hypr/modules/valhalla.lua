-------------------------
-- VALHALLA (Super + Z)
-------------------------
-- Brings back the last closed app, newest first. Only how to start it is noted,
-- in memory, so unsaved work and open tabs are not restored.
local LIMIT = 10
local SKIP = { bifrost = true, [""] = true } -- the scratchpad restarts itself
local fallen = {}

local function read(path, how)
	local file = io.open(path, "rb")
	if not file then return end
	local text = file:read(how)
	file:close()
	return text
end

local function launch_command(pid)
	-- Flatpak apps start through flatpak, not the program inside the sandbox
	local info = read("/proc/" .. pid .. "/root/.flatpak-info", "a")
	local app = info and info:match("\nname=([%w%._%-]+)")
	if app then return "flatpak run " .. app end

	local args = {}
	for arg in (read("/proc/" .. pid .. "/cmdline", "a") or ""):gmatch("[^%z]+") do
		args[#args + 1] = "'" .. arg:gsub("'", "'\\''") .. "'"
	end
	if #args > 0 then return table.concat(args, " ") end
end

-- Noted when a window opens, because the program is often gone once it closes
local living = {}
local function greet(window)
	if not window or SKIP[window.class] or not window.pid or window.pid <= 0 then return end
	living[window.stable_id] = { pid = window.pid, command = launch_command(window.pid) }
end

hl.on("window.open", greet)
hl.on("config.reloaded", function() -- windows that were already open
	for _, window in ipairs(hl.get_windows()) do greet(window) end
end)

hl.on("window.close", function(window)
	local app = window and living[window.stable_id]
	if not app then return end
	living[window.stable_id] = nil
	if not app.command then return end
	-- A floating window of an app that is still open is a dialog
	if window.floating then
		for _, other in pairs(living) do
			if other.pid == app.pid then return end
		end
	end
	fallen[#fallen + 1] = app.command
	if #fallen > LIMIT then table.remove(fallen, 1) end
end)

hl.bind("SUPER + Z", function()
	local command = table.remove(fallen)
	if command then hl.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/feats.py note revive") end
	hl.exec_cmd(command or "notify-send -a 'Thor Hyprland' 'ᛟ Valhalla is empty' 'No closed app to bring back'")
end, { description = "Windows: Bring back the last closed app" })
