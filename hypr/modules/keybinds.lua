-------------------------
-- KEYBINDS
-------------------------
local mainMod = "SUPER"

-- Standard Apps (Super + Return: Kitty with Thunder Animation & Audio Strike)
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/launch_kitty.sh"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("brave"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("thunar"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("kitty -e yazi"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("flatpak run --command=YACReaderLibrary com.yacreader.YACReader"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("kitty --class tsuiyomi -o window_margin_width=0 -e " .. os.getenv("HOME") .. "/.local/bin/tsuiyomi"))

-- Window Management
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen()) -- True fullscreen (overlaps gaps/borders)
hl.bind(mainMod .. " + D", function()
	hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized" }))
end)

-- Workspaces (1 through 9, and 0 for workspace 10)
hl.bind(mainMod .. " + 1", hl.dsp.focus({ workspace = 1 }))
hl.bind(mainMod .. " + 2", hl.dsp.focus({ workspace = 2 }))
hl.bind(mainMod .. " + 3", hl.dsp.focus({ workspace = 3 }))
hl.bind(mainMod .. " + 4", hl.dsp.focus({ workspace = 4 }))
hl.bind(mainMod .. " + 5", hl.dsp.focus({ workspace = 5 }))
hl.bind(mainMod .. " + 6", hl.dsp.focus({ workspace = 6 }))
hl.bind(mainMod .. " + 7", hl.dsp.focus({ workspace = 7 }))
hl.bind(mainMod .. " + 8", hl.dsp.focus({ workspace = 8 }))
hl.bind(mainMod .. " + 9", hl.dsp.focus({ workspace = 9 }))
hl.bind(mainMod .. " + 0", hl.dsp.focus({ workspace = 10 }))
-- Super + Alt + number (move window to workspace) lives in senses.lua

-- Resize binds
hl.bind("SUPER + CTRL + right", hl.dsp.window.resize({ x = 40, y = 0, relative = true }))
hl.bind("SUPER + CTRL + left", hl.dsp.window.resize({ x = -40, y = 0, relative = true }))
hl.bind("SUPER + CTRL + up", hl.dsp.window.resize({ x = 0, y = -40, relative = true }))
hl.bind("SUPER + CTRL + down", hl.dsp.window.resize({ x = 0, y = 40, relative = true }))

-- Mouse binds
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Rofi bind
hl.bind("SUPER + R", hl.dsp.exec_cmd("rofi -show drun"))
-- Heimdall: search windows, clipboard and files (Super + Space)
hl.bind("SUPER + space", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/heimdall.py"))
-- Emoji picker (Super + .)
hl.bind("SUPER + period", hl.dsp.exec_cmd("rofimoji --action copy"))

-- Screenshots (with Thor electric audio snap)
hl.bind("Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/screenshot.sh region clipboard"))
hl.bind("SUPER + Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/screenshot.sh region file"))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/screenshot.sh output file"))
-- The lightning screenshot overlay shows a frozen frame, so it must not animate in
hl.layer_rule({ name = "storm-shot", match = { namespace = "storm-shot" }, no_anim = true })

-- Lock Screen (Super + L, with Mjolnir strike audio cue)
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/lock.sh"))

-- Thor Screen Shader Toggle (Super + Shift + S)
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/toggle_shader.sh"))

-- Odin's Sleep: switch battery mode by hand (Super + Shift + O)
hl.bind(mainMod .. " + SHIFT + O", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/power_mode.sh toggle"))

-- Worthy Mode: effects off, performance profile (Super + Shift + W)
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/power_mode.sh worthy"))
