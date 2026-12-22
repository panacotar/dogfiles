# Captured environment

- Captured: 2026-10-25
- Omarchy package: `4.0.6-1`
- Preferred theme: `lupine` (light; updated 2026-10-29)
- Desktop shortcut: Super + Shift + A launches `codex-desktop` (package `openai-codex-desktop`).
- Touchpad: natural scrolling enabled.
- Monitor settings: automatic preferred output/mode/scale, with `GDK_SCALE=2`.

Install Omarchy before applying these files. They use Omarchy's Lua-based
Hyprland configuration and installed helpers; they are not standalone Hyprland
configuration. Review compatibility when restoring onto a different Omarchy
version. Omarchy updates or refresh commands may replace linked files: check
`git diff` and rerun the installer if a link is replaced.

Personal destinations declared in `conf/common.links` and `conf/shell.links` always
take priority, including when running `omarchy/install.sh` directly. The desktop
installer skips those destinations; bootstrap installs the personal links.

Apply the preferred light theme manually after installation (the installer does
not change themes):

```bash
omarchy theme set lupine
```

This applies the Lupine palette and sets the system color preference to light.

Generated colors/backgrounds under `~/.local/state/omarchy/current` are not
tracked. Terminal configs retain their references to those generated files.
Bundled invitation hooks and sample hooks are intentionally excluded.

## Custom shell plugins

The full bootstrap restores the manually added Git plugins in [plugins.txt](plugins.txt)
to `~/.config/omarchy/plugins/` at the recorded commits when they are missing.
The list includes macOS Style Dock (`macos.dock`). Its enabled state and the
bar layout are stored in [shell.json](config/omarchy/shell.json).

To keep a new Git plugin, add its manifest ID, HTTPS repository URL, and full
commit SHA to `plugins.txt`. Use `omarchy plugin list` to see the installed IDs
and `git -C ~/.config/omarchy/plugins/<id> rev-parse HEAD` to get its installed
revision. Include any resulting `shell.json` changes when committing.

## Undo installation

The installer prints the backup directory for each run. To undo a file, remove
its installed symbolic link and move the corresponding original file or link
from that backup directory back to the same path under `~/.config`. If there
was no original file, just remove the installed link. Back up any later edits
before undoing. Reload Hyprland and check its configuration errors afterward.
