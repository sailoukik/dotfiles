# Brain_Shell Thor patches

`thor.patch` holds my changes to [Brain_Shell](https://github.com/Brainitech/Brain_Shell) (AGPL-3.0), based on **v0.2.2** (`4b647c3`):

- Mjölnir notification toast
- Thor borders and gaps left under Hyprland's control
- Fan control module
- Storm-colored music visualizer that no longer rebuilds its bars every frame, and no hidden scrolling titles (46% to 11% of a core while playing)
- Living wallpaper with depth parallax, and idle detection for the saga
- Thor palette across the bar and every panel: gold accents, cyan edges, and readable text on selected buttons
- Muted notifications now leave the list once closed
- Elder Futhark rune workspaces (needs `noto-fonts` for the runes)
- Idle and lockscreen config, with screen-off fixed for Lua Hyprland
- Launcher spinner no longer animates while hidden (about 20% of a CPU core saved)

`hyprlock.conf` contains absolute `/home/loukik` paths, so change them for another user.

## Apply
```bash
git clone https://github.com/Brainitech/Brain_Shell.git ~/.local/src/Brain_Shell
cd ~/.local/src/Brain_Shell
git checkout 4b647c3
git apply ~/dotfiles/brain_shell/thor.patch
```

## Refresh after changing Brain_Shell
```bash
cd ~/.local/src/Brain_Shell
git add -N src
git diff --binary HEAD -- . ':!*.bak' ':!src/config/colors.conf' > ~/dotfiles/brain_shell/thor.patch
```
