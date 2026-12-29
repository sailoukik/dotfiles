-------------------------
-- SAGA STATS
-------------------------
-- Notes the class of the focused app (never window titles) once a minute and on
-- each switch, in ~/.local/state/thor/saga. Read by scripts/saga.py.
-- Brain_Shell sets thor_idle while you are away.
local dir = os.getenv("HOME") .. "/.local/state/thor/saga/"
local last

local function note(class)
	last = class
	local file = io.open(dir .. os.date("%Y-%m-%d") .. ".log", "a")
	if not file then return end
	file:write(os.time(), "\t", (class:gsub("%c", " ")), "\n")
	file:close()
end

local function tick(force)
	local window = hl.get_active_window()
	local class = thor_idle and "-" or window and window.class or "desktop"
	if class == "" then class = "unknown" end
	if class ~= last or (force and class ~= "-") then note(class) end
end

hl.exec_cmd("mkdir -p " .. dir)
hl.on("window.active", function() tick(false) end)
hl.timer(function() tick(true) end, { timeout = 60000, type = "repeat" })

hl.bind("SUPER + S", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/overlay.sh saga"), { description = "Thor: Saga of your day" })
hl.layer_rule({ name = "thor-saga", match = { namespace = "thor-saga" }, blur = true, ignore_alpha = 0.3 })
