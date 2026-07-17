# yazi-jump-from-dialog

Use [Yazi](https://github.com/sxyazi/yazi) with [fzf](https://github.com/junegunn/fzf) to quickly pick files or folders from any application's "Open File" dialog on Wayland.

The workflow:

1. Press a global shortcut inside a file dialog.
2. A floating Yazi window opens at the dialog's current path.
3. Navigate or search with fzf, select a file/folder, and press `Y`.
4. The dialog jumps to (or selects) that path automatically.

## Features

- **Global hotkey** via [niri](https://github.com/YaLTeR/niri).
- **Fast mode** (`Mod+P`) opens Yazi instantly using recent history.
- **Dialog-path mode** (`Mod+Ctrl+P`) reads the dialog's current location first.
- **XWayland support** for apps like WeChat / OnlyOffice (Linux/Wine).
- **Native Wayland fast path** via [wtype](https://github.com/atx/wtype).
- **fzf recent-files integration** — history file mixes recent paths with the current directory.
- **Esc** exits Yazi immediately.

## Dependencies

Required:

- `yazi`
- `ghostty` or `foot` (foot is used by default for the jump window; ghostty is the fallback)
- `niri`
- `wl-clipboard` (`wl-copy`, `wl-paste`)
- `dotool`
- `fzf`
- `fd`

Optional but recommended:

- `wtype` — much faster than `dotool` on native Wayland.
- `xdotool` — used for XWayland windows.

## Install

1. Copy the script to your PATH:

   ```sh
   cp bin/yazi-jump-from-dialog ~/.local/bin/
   chmod +x ~/.local/bin/yazi-jump-from-dialog
   ```

2. Install the Yazi plugin and keymap:

   ```sh
   mkdir -p ~/.config/yazi/plugins/jump-fzf.yazi
   cp config/yazi/keymap.toml ~/.config/yazi/
   cp config/yazi/plugins/jump-fzf.yazi/main.lua ~/.config/yazi/plugins/jump-fzf.yazi/
   ```

3. Install the foot theme (used by the jump window):

   ```sh
   mkdir -p ~/.config/foot
   cp config/foot/foot-yazi.ini ~/.config/foot/
   ```

4. Add the niri snippets to your config:

   - `config/niri/window-rule.kdl` → add to `~/.config/niri/config.kdl`
   - `config/niri/binds.kdl` → add to your niri binds file (e.g. `~/.config/niri/dms/binds.kdl`)

5. Reload niri:

   ```sh
   niri msg action reload-config
   ```

## Usage

In any file dialog:

- `Mod+P` — open Yazi quickly from the most recent path.
- `Mod+Ctrl+P` — read the dialog's current path first, then open Yazi there.

Inside Yazi:

- `Y` — select the hovered file/folder and jump the dialog to it.
- `Enter` / `l` — enter a directory.
- `q` — quit Yazi; if you are inside a directory, the dialog will jump into it.
- `Esc` — quit Yazi immediately.
- `Ctrl+F` — fzf search current directory + recent paths.

## Notes

- The script stores recent paths in `~/.local/share/yazi-jump/history`.
- For XWayland/Wine dialogs (e.g. WeChat), the path is pasted via the clipboard because typing character-by-character can trigger input-method issues.
- For native Wayland dialogs, `wtype` types the path directly when available.

## Cleanup of old/unused files

If you previously used earlier iterations of this setup, the following files are no longer needed and can be removed:

- `~/.local/bin/yazi-jump-copy`
- `~/.local/bin/yazi-jump-paste`
- `~/.local/bin/yazi-jump-select`
- `~/.config/yazi/plugins/jump-send.yazi/`

## License

MIT
