-- SAFE BASE CONFIG FOR HYPRLAND 0.56+
local modules_dir = os.getenv("HOME") .. "/.config/hypr/modules/"

-- Current power mode (thor, odin or worthy), kept by scripts/power_mode.sh
local mode_file = io.open((os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/thor_power_mode")
thor_mode = mode_file and mode_file:read("l") or "thor"
if mode_file then mode_file:close() end

-- Load Modules
dofile(modules_dir .. "monitors.lua")
dofile(modules_dir .. "autostart.lua")
dofile(modules_dir .. "look_and_feel.lua")
dofile(modules_dir .. "animations.lua")
dofile(modules_dir .. "keybinds.lua")
dofile(modules_dir .. "scratchpad.lua")
dofile(modules_dir .. "realms.lua")
dofile(modules_dir .. "senses.lua")
dofile(modules_dir .. "saga.lua")
dofile(modules_dir .. "feats.lua")
dofile(modules_dir .. "valhalla.lua")
dofile(modules_dir .. "uru.lua")

-- >>> Brain Shell Startup >>>
--dofile(os.getenv("HOME") .. "/.config/Brain_Shell/BrainShell-hyprland.lua")
-- <<< Brain Shell Startup <<<
