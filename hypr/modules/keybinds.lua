-------------------------
-- KEYBINDS
-------------------------
local mainMod = "SUPER"

-- Standard Apps (Super + Return: Kitty with Thunder Animation & Audio Strike)
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/launch_kitty.sh"), { description = "Apps: Terminal" })
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("brave"), { description = "Apps: Browser" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("thunar"), { description = "Apps: Files" })
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("kitty -e yazi"), { description = "Apps: Files in the terminal" })
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("flatpak run --command=YACReaderLibrary com.yacreader.YACReader"), { description = "Apps: Comics" })
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("kitty --class tsuiyomi -o window_margin_width=0 -e " .. os.getenv("HOME") .. "/.local/bin/tsuiyomi"), { description = "Apps: Manga" })

-- Window Management
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Windows: Close" })
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen(), { description = "Windows: Fullscreen" }) -- True fullscreen (overlaps gaps/borders)
hl.bind(mainMod .. " + D", function()
	hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized" }))
end, { description = "Windows: Maximize" })

-- Workspaces (1 through 9, and 0 for workspace 10)
for i = 1, 10 do
	hl.bind(mainMod .. " + " .. (i % 10), hl.dsp.focus({ workspace = i }), { description = "Realms: Travel to a realm" })
end
-- Super + Alt + number (move window to workspace) lives in senses.lua

-- Resize binds
hl.bind("SUPER + CTRL + right", hl.dsp.window.resize({ x = 40, y = 0, relative = true }), { description = "Windows: Resize" })
hl.bind("SUPER + CTRL + left", hl.dsp.window.resize({ x = -40, y = 0, relative = true }), { description = "Windows: Resize" })
hl.bind("SUPER + CTRL + up", hl.dsp.window.resize({ x = 0, y = -40, relative = true }), { description = "Windows: Resize" })
hl.bind("SUPER + CTRL + down", hl.dsp.window.resize({ x = 0, y = 40, relative = true }), { description = "Windows: Resize" })

-- Mouse binds
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true, description = "Windows: Move with the mouse" })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Windows: Resize with the mouse" })

-- Rofi bind
hl.bind("SUPER + R", hl.dsp.exec_cmd("rofi -show drun"), { description = "Apps: App launcher" })
-- Heimdall: search windows, clipboard and files (Super + Space)
hl.bind("SUPER + space", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/heimdall.py"), { description = "Apps: Heimdall search" })
-- Emoji picker (Super + .)
hl.bind("SUPER + period", hl.dsp.exec_cmd("rofimoji --action copy"), { description = "Apps: Emoji picker" })

-- Screenshots (with Thor electric audio snap)
hl.bind("Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/screenshot.sh region clipboard"), { description = "Capture: Screenshot to clipboard" })
hl.bind("SUPER + Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/screenshot.sh region file"), { description = "Capture: Screenshot to file" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/screenshot.sh output file"), { description = "Capture: Whole monitor to file" })
-- The lightning screenshot overlay shows a frozen frame, so it must not animate in
hl.layer_rule({ name = "storm-shot", match = { namespace = "storm-shot" }, no_anim = true })

-- Lock Screen (Super + L, with Mjolnir strike audio cue)
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/lock.sh"), { description = "Thor: Lock screen" })

-- Thor Screen Shader Toggle (Super + Shift + S)
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/toggle_shader.sh"), { description = "Thor: Storm shader" })

-- Odin's Sleep: switch battery mode by hand (Super + Shift + O)
hl.bind(mainMod .. " + SHIFT + O", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/power_mode.sh toggle"), { description = "Thor: Odin's Sleep" })

-- Worthy Mode: effects off, performance profile (Super + Shift + W)
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.config/hypr/scripts/power_mode.sh worthy"), { description = "Thor: Worthy Mode" })

-- Bifrost overview of all realms (Super + Tab) and the shortcut tablet (Super + /)
local overlay = os.getenv("HOME") .. "/.config/hypr/scripts/overlay.sh "
hl.bind(mainMod .. " + Tab", hl.dsp.exec_cmd(overlay .. "overview"), { description = "Realms: Bifrost overview" })
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd(overlay .. "runes"), { description = "Thor: This shortcut tablet" })
-- Mjolnir power menu, also on the power key (scripts/power_key.sh)
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd(overlay .. "power"), { description = "Thor: Power menu" })
hl.bind("XF86PowerOff", hl.dsp.exec_cmd(overlay .. "power"), { description = "Thor: Power menu" })
for _, name in ipairs({ "thor-overview", "thor-runes", "thor-power" }) do
	hl.layer_rule({ name = name, match = { namespace = name }, blur = true, ignore_alpha = 0.2 })
end
