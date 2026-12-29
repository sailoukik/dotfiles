# ⚡ Thor God of Thunder - Hyprland Dotfiles

> *"Whosoever holds this hammer, if he be worthy, shall possess the power of Thor."*

A competition-grade, immersive Linux desktop environment built on **Hyprland** with native **Lua configuration**, dynamic Asgardian & electric lightning aesthetics, tactile auditory feedback, and Norse runic detailing inspired by zacoons' championship rice (*"Rivendell"*).

---

## 🌩️ Showcase & Key Features

* **⚡ Zacoons-Inspired Thunder Terminal Summoning**:
  Launching Kitty (`Super + Return`) triggers a synchronized multi-sensory strike:
  * **60ms Lightning Screen Strobe**: Fast GLES 3.0 shader pulse (`lightning_flash.frag`) illuminating the entire desktop in blinding electric white/cyan.
  * **Synthesized Thunderclap Audio**: Atmospheric static ionization crackle transitioning into a deep, rolling sub-bass thunder boom (`thunder_strike.wav`).
  * **Mechanical Hammer-Strike Pop-in**: High-energy spring physics (`stiffness = 1450`, `mass = 0.8`) causing the terminal to explode open with an immediate physical settle.

* **🌀 Rotating Quad-Color Electric Borders**:
  Active windows are framed in a continuously revolving 4-color gradient:
  * **Radiant Asgard Gold** (`#FFD700`)
  * **Electric Lightning Cyan** (`#00F0FF`)
  * **Deep Thunder Blue** (`#1A365D`)
  * **Bifrost Prismatic Violet** (`#9B51E0`)

* **ᚠ Rune Workspaces**:
  Workspaces 1-10 appear in the bar as the first ten Elder Futhark runes: `ᚠ ᚢ ᚦ ᚨ ᚱ ᚲ ᚷ ᚹ ᚺ ᚾ`. Gold is active, cyan is in use, red wants attention. Part of the [Brain_Shell patch](brain_shell/README.md).

* **ᛞ Storm Wallpapers**:
  The Thor sky changes through the day: rose dawn (05:00), blue storm (08:00), violet and gold dusk (17:00), and an aurora at night (20:00). A wallpaper you pick yourself is left alone. Try one with `~/.config/hypr/scripts/storm_wallpaper.sh dusk`.

* **⚒ Uru Forge Borders**:
  Windows sit in engraved metal frames with gold-trimmed rune corners, drawn for this rice and rendered by zacoons' [imgborders](https://codeberg.org/zacoons/imgborders) plugin. Run `~/.config/hypr/scripts/uru_borders.sh build` once, and again after each Hyprland update, then log in again. Without a matching build, windows keep the normal borders.

* **ᛟ Nine Realms**:
  Each workspace has its own border colors and glow: Asgard, Midgard, Thrudheim, Alfheim, Vanaheim, Muspelheim, Nidavellir, Jotunheim, Niflheim and Helheim.

* **🔨 Hammer Throw & Window Sounds**:
  Moving a window to another workspace throws it with a whoosh and a flash. Windows open with a metal clang and close with a fading rumble. All silent in Worthy Mode.

* **📸 Lightning Screenshots (`Print`)**:
  The screen freezes and lightning bolts leap from its corners to grip your selection, with a thunderclap on capture. Built with Quickshell, needs ImageMagick, and only runs while you are selecting. Falls back to `hyprshot` without Quickshell.

* **✨ Electric Cyan Shadow Glow & Focus Dimming**:
  Active windows project an electric neon aura (`0x8800E5FF`, 24px range) that blooms smoothly onto the workspace, while inactive windows are subtly dimmed (`dim_strength = 0.08`) so your focused task commands total visual attention.

* **🌌 GLES 3.0 Atmospheric Screen Shader**:
  A modern post-processing screen shader (`thor_vibrance.frag`) that dynamically enhances electric blue midtones, highlights golden luminances, and adds a storm vignette across the display—toggled instantly via `Super + Shift + S`.

* **⚡ Custom Thor Rofi Launcher (`Super + R`)**:
  A floating centered modal with a translucent Midnight Storm container (`#0B0E14E6`), Electric Cyan perimeter border, Asgard Gold `⚡ Realm` prompt badge, and Mjölnir-styled selection pills.

* **ᚺ Heimdall, the All-Seeing Search (`Super + Space`)**:
  One menu for open windows, clipboard history and files in your home folder. Add `win`, `clip` or `file` to a search to narrow it. Hidden and git-ignored files are left out.

* **🌈 Bifrost Scratchpad (``Super + ` ``)**:
  A drop-down terminal with a six-color rainbow border that opens over any workspace. Whatever is running in it keeps going while it is hidden.

* **🐱 Handcrafted Thor Kitty Terminal Theme**:
  Standalone `thor_theme.conf` featuring Asgard gold active tabs, electric cyan beam cursor, and high-contrast Norse terminal color palette.

* **ᛟ Odin's Sleep Battery Mode**:
  Unplugging the charger stops the rotating border, drops shadows and lightens blur. Plugging back in restores the full storm with a lightning flash and thunder strike.

* **ᛏ Worthy Mode**:
  One key for gaming and compiling. Turns off animations, blur, shadows, gaps and rounding, and switches to the performance power profile. Leaving it restores the previous profile and effects. Changing the profile uses Brain_Shell's fan control helper and may ask for your password.

* **ᚺ Ragnarok Alerts**:
  Active borders pulse red when the battery drops to 15% or the CPU holds 95°C, then stay red until you plug in or it cools below 88°C. Preview it with `~/.config/hypr/scripts/ragnarok.sh test`.

* **🔊 Complete Tactile Audio Feedback**:
  Synthesized 44.1kHz sound effects wired into core desktop interactions:
  * **`thunder_strike.wav`**: Terminal launch strike.
  * **`electric_snap.wav`**: High-frequency discharge on whole-monitor screenshots.
  * **`mjolnir_strike.wav`**: Heavy metallic hammer strike on session lock.

* **🎵 8-Stage Electric CAVA Visualizer**:
  Transforms system audio frequencies into jumping electrical frequency arcs from Midnight Storm (`#0B0E14`) up to Asgard Gold (`#FFD700`).

* **ᚦ Elder Futhark Norse Starship Prompt & Fastfetch Mjölnir ASCII**:
  Prompt utilizing authentic runes (`ᚦ` Thurisaz for user might, `ᛋ` Sowilo for lightning execution status, `ᚱ` Raido for path journey) alongside a minimalist ASCII Mjölnir system spec card.

* **🌈 Bifrost Overview (`Super + Tab`)**:
  All ten realms on the branches of Yggdrasil, with a preview of every window. Click a realm or window to travel there, or drag a window to throw it to another realm. Each window is captured once, so nothing keeps drawing.

* **⚒ Mjölnir Power Menu (`Super + Escape` or the power key)**:
  Lock, sleep, restart, shut down or log out from a ring of runes. Hold your choice while lightning charges the hammer, and let go early to cancel. Log out uses `hyprshutdown`, which closes apps properly first.

* **🛡 Valhalla (`Super + Z`)**:
  Brings back the last closed app, up to ten in a row. It starts the app again, so unsaved work and open tabs are not restored.

* **🏆 Feats of Thor (`Super + G`)**:
  Eighteen achievements for commits, streaks, hammer throws, screenshots, days of saga and staying clear of Ragnarok. A new one brings a gold banner and thunder, which waits while you are in Worthy Mode or locked. Add your own in `scripts/feats.py`.

* **ᚱ Shortcut Tablet (`Super + /`)**:
  A searchable list of every shortcut, read from the running Hyprland. Give a new bind a `description = "Apps: Name"` and it shows up by itself.

* **⚒ Mjölnir Lock Screen**:
  The hammer slams down when you lock, a rune lights up for each character you type, and a wrong password leaves it unmoved: *You are not worthy*. Hyprland itself keeps the session locked, and `hyprlock` takes over if anything goes wrong. `Plain lock` switches to it by hand.

* **🏔 Living Wallpaper**:
  Thor, the lightning and the army move at different depths as the pointer crosses the bare desktop. Draws nothing while the pointer is still or over a window, and rests in Odin's Sleep and Worthy Mode.

* **ᛊ Saga (`Super + S`)**:
  Your day told as a Norse saga: screen time, top apps, your commits and screenshots. Use the arrow keys for earlier days. Only app names and times are noted, in `~/.local/state/thor/saga`, and nothing leaves the computer.

* **🔒 Bifrost Lockscreen (`hyprlock`, the fallback)**:
  Heavy Gaussian-blurred storm backdrop, golden runic clock, and glowing dual-gradient input field with authentic worthiness dialogues.

---

## 🎨 Color Palette

| Color | Hex | Role |
| :--- | :--- | :--- |
| **Asgard Gold** | `#FFD700` | Primary accent, focused highlights, runic clock, prompt badges |
| **Electric Cyan** | `#00F0FF` | Lightning arcs, secondary borders, glowing window aura, cursor |
| **Thunder Blue** | `#1A365D` | Deep gradient base, selection containers, window headers |
| **Bifrost Violet** | `#9B51E0` | Prismatic gradient transitions and secondary terminal accents |
| **Midnight Storm** | `#0B0E14` | Deep background surfaces, modal containers, and input fields |
| **Mjölnir Silver** | `#A2B2C8` | Inactive borders, secondary typography, and structural dividers |

---

## ⌨️ Keybindings

| Keybinding | Action |
| :--- | :--- |
| `Super + Return` | **Summon Kitty Terminal** *(+ Lightning Flash & Thunder Strike)* |
| ``Super + ` `` | **Bifrost Scratchpad**: Show / Hide the Drop-Down Terminal |
| `Super + R` | **Summon Realm Launcher (Rofi)** |
| `Super + Space` | **Heimdall**: Search Windows, Clipboard & Files *(Alt + Enter opens a file's folder)* |
| `Super + W` | Launch Brave Browser |
| `Super + E` | Launch Thunar File Manager |
| `Super + Shift + E` | Launch Yazi Terminal File Manager |
| `Super + C` | Launch YACReaderLibrary (Comics) |
| `Super + Shift + C` | Launch `tsuiyomi` in Fullscreen Kitty |
| `Super + .` | Emoji Picker (`rofimoji`) |
| `Super + Q` | Close Active Window |
| `Super + F` | Fullscreen Window (True fullscreen) |
| `Super + D` | Maximize Window |
| `Super + 1` - `0` | Switch Workspace 1-10 |
| `Super + Alt + 1` - `0` | **Hammer Throw**: Move Active Window to Workspace |
| `Super + Ctrl + Arrows` | Resize Active Window |
| `Print` | **Lightning Screenshot** to Clipboard *(Drag, Click a Window, or Enter for Full Screen)* |
| `Super + Print` | Lightning Screenshot Saved to `~/Pictures/Screenshots` |
| `Shift + Print` | Save the Whole Monitor |
| `Super + L` | **Mjölnir Lock Screen** |
| `Super + S` | **Saga** of Your Day |
| `Super + Tab` | **Bifrost Overview** of All Workspaces |
| `Super + /` | Searchable **Shortcut Tablet** |
| `Super + G` | **Feats of Thor** |
| `Super + Escape` / Power Key | **Mjölnir Power Menu** *(Hold to Choose)* |
| `Super + Z` | **Valhalla**: Bring Back the Last Closed App |
| `Super + Shift + S` | Toggle Thor Atmospheric Screen Shader |
| `Super + Shift + O` | Toggle Odin's Sleep Battery Mode |
| `Super + Shift + W` | Toggle Worthy Mode (Maximum Performance) |
| `Super + Left / Right Mouse Drag` | Move / Resize Window |

---

## 🚀 Installation & Deployment

### 1. Clone the repository
```bash
git clone https://github.com/sailoukik/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### 2. Optional App Dependencies
These back the file manager, comic reader, automount and Heimdall search features:
```bash
sudo pacman -S --needed udiskie yazi thunar flatpak fd cliphist wl-clipboard python
flatpak install flathub com.yacreader.YACReader
```
`Super + Shift + C` also expects a `tsuiyomi` executable at `~/.local/bin/tsuiyomi`, which is installed separately.

### 3. Deploy Symlinks
Run the automated installer script:
```bash
chmod +x install.sh
./install.sh
```

The installer lists any missing optional apps (it never installs packages itself) and safely creates timestamped backups of any existing configurations before creating pure symlinks into `~/.config/`. Any future changes you make on your desktop immediately reflect in your git repository.

---

## 📂 Repository Structure

```
~/dotfiles/
├── install.sh                  # ⚡ Asgardian Symlink & Stow deployer
├── README.md                   # 📖 Showcase, keybinding reference & docs
├── LICENSE                     # ⚖️ MIT License
├── hypr/                       # 🪟 Hyprland Ecosystem
│   ├── hyprland.lua            # Master entrypoint loader
│   ├── hyprlock.conf           # 🔒 Bifrost Lockscreen
│   ├── hypridle.conf           # 💤 Idle & sleep daemon config
│   ├── modules/                # 🧩 Clean Modular Lua Configuration
│   │   ├── monitors.lua        # Display outputs, 120Hz refresh rate, scaling
│   │   ├── autostart.lua       # Startup daemons (swww, hypridle, quickshell, polkit, cliphist, udiskie)
│   │   ├── look_and_feel.lua   # Quad-color borders, cyan shadows, blur, dimming
│   │   ├── animations.lua      # Spring physics, layer pops, shadow blooms
│   │   ├── keybinds.lua        # App launchers, window management, audio triggers
│   │   ├── scratchpad.lua      # Bifrost drop-down terminal
│   │   ├── realms.lua          # Border colors for each workspace
│   │   ├── senses.lua          # Window sounds and hammer throw
│   │   ├── saga.lua            # Notes the focused app for the saga
│   │   ├── feats.lua           # Checks for new feats
│   │   ├── valhalla.lua        # Remembers closed apps
│   │   └── uru.lua             # Metal window frame settings
│   ├── assets/                 # Metal frame, hammer and wallpaper depth map
│   ├── quickshell/             # Overview, power menu, shortcut tablet, saga, feats, lock screen, screenshots, parallax shader
│   ├── shaders/                # 🌌 GLES 3.0 Post-Processing Shaders
│   │   ├── thor_vibrance.frag  # Atmospheric color grading & storm vignette
│   │   └── lightning_flash.frag# High-intensity 60ms thunder strobe
│   ├── scripts/                # 🛠️ Helper Scripts
│   │   ├── launch_kitty.sh     # Terminal summoner (Sound + Flash + Launch)
│   │   ├── thunder_flash.sh    # Lightning strobe controller
│   │   ├── toggle_shader.sh    # Atmospheric shader toggle
│   │   ├── power_mode.sh       # Odin's Sleep and Worthy Mode
│   │   ├── ragnarok.sh         # Low battery and overheating border alerts
│   │   ├── heimdall.py         # Window, clipboard and file search
│   │   ├── storm_wallpaper.sh  # Time-of-day wallpapers
│   │   ├── uru_borders.sh      # Build and load the metal frame plugin
│   │   ├── screenshot.sh       # Screenshot capture and saving
│   │   └── lock.sh             # Mjölnir lock screen with hyprlock as fallback
│   │   ├── overlay.sh          # Open or close the saga, feats, overview, tablet and power menu
│   │   ├── power_key.sh        # Hands the power key to the power menu
│   │   ├── feats.py            # Feats, their goals and progress
│   │   ├── saga.py             # Numbers and verses for the saga card
│   ├── sounds/                 # 🔊 Synthesized 44.1kHz Audio Effects
│   │   ├── thunder_strike.wav  # Dual-phase lightning boom & sub-bass rumble
│   │   ├── electric_snap.wav   # Static electric discharge
│   │   └── mjolnir_strike.wav  # Metallic hammer impact chime
│   └── wallpapers/             # 🖼️ Desktop Wallpapers (Thor edition)
├── kitty/                      # 🐱 Kitty Terminal
│   ├── kitty.conf              # Font, padding, keybinds, and kitten search
│   └── thor_theme.conf         # Dedicated Thor color palette & Asgard tabs
├── rofi/                       # ⚡ Rofi Application Launcher
│   └── config.rasi             # Thor Realm theme, centered floating modal
├── waybar/                     # 📊 Waybar Status Bar
│   ├── config.jsonc            # Clean modular layout
│   └── style.css               # Themed styling & borders
├── brain_shell/                # 🐚 Thor patch for Brain_Shell (Quickshell)
│   ├── thor.patch              # Toast, fan control, idle and performance fixes
│   └── README.md               # How to apply and refresh the patch
├── cava/                       # 🎵 CAVA Audio Visualizer
│   └── config                  # 8-stage electric gradient configuration
├── fastfetch/                  # 🛡️ Fastfetch System Information
│   ├── config.jsonc            # Custom Norse metric layout
│   └── thor_logo.txt           # Minimalist Mjölnir ASCII art
└── starship/                   # ᚦ Starship Shell Prompt
    └── starship.toml           # Elder Futhark runes & electric color pills
```
