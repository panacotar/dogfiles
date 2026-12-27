# Captured environment

- Captured: 2026-10-25
- Omarchy package: `4.0.6-1`
- Preferred theme: `lupine` (light; updated 2026-10-29)
- Desktop shortcut: Super + Shift + A launches `codex-desktop` (package `openai-codex-desktop`).
- Touchpad: natural scrolling enabled.
- Both displays use 150% scaling. The Samsung 4K display sits left of the
  1080p laptop. Other outputs default to 200%. GTK uses `GDK_SCALE=2`.

Run `bash omarchy/install.sh --include-monitors` from the repository root
to restore this layout. The default install skips it. Check the connector
names with `hyprctl monitors all` before restoring on different hardware.
Edit `omarchy/config/hypr/monitors.lua` to save changes in Git. The Omarchy
monitor panel saves overrides separately in `~/.local/state/omarchy/monitors/settings`.
Those overrides take priority and are outside this backup.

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
The list includes Stay Awake Sessions (`ignibyte.stay-awake-sessions`) and Alt+Tab
(`vbrosseau.alttab`).
Plugin enablement and the bar layout are stored
in [shell.json](config/omarchy/shell.json).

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

## Floating workspaces

The installer copies `omarchy/state/omarchy/workspace-layouts/default.lua` to
`${XDG_STATE_HOME:-$HOME/.local/state}/omarchy/workspace-layouts/default.lua`
when no default exists. Omarchy loads this regular state file at login and on
config reload, making floating the default for workspaces without an override.
Rerunning the installer preserves any later choice made in Appearance > Workspace
Layout. Super + L cycles the current workspace's mode and saves its override.

`general.layout` in `hypr/looknfeel.lua` stays `dwindle`: Hyprland silently falls
back to dwindle for `"floating"`. Floating must use `o.workspace_mode` instead.
The mode floats windows and enables Omarchy's titlebars. To check persistence,
run `hyprctl reload`, `hyprctl configerrors`, and
`omarchy hyprland workspace layout current`. A floating workspace still reports
`tiledLayout: dwindle` through Hyprland; inspect window `floating` flags or use
Omarchy's mode command instead.

## Hot corners

Pause the pointer in the bottom-left corner of any display for one second to
turn off all displays. This does not immediately lock or suspend the laptop.
Move the pointer or press a key to wake the displays. Normal idle locking still
applies; use Stay Awake Sessions in `sleep` scope to prevent suspension while
seeding. The hot corner itself does not create or extend a sleep inhibitor.

Settings live in `omarchy/config/hypr/hotcorners.lua`, linked by the installer
into `~/.config/hypr/hotcorners.lua` and loaded by `hyprland.lua`. Its settings
table controls `enabled`, `interval_ms` (250), `dwell_ms` (1000), `size` (5 logical
pixels), and `corners`. Set any of `top_left`, `top_right`, `bottom_left`, or
`bottom_right` to `"display_off"`, or `false` to leave it inactive. To disable all
hot corners, set `enabled = false` and reload Hyprland.

Cursor checks run inside Hyprland four times per second without launching
processes. Sampling can add up to 250 ms to activation time and cannot detect
excursions that happen entirely between checks. Each visit fires once; leave
the active corner before using it again. Loading/reloading while the pointer
is already in the corner also requires leaving first. Monitor geometry is read
live, including scaling, rotation, and layout changes.

After changing settings, run `hyprctl reload` and `hyprctl configerrors`.
Run the offline behavior checks with `lua tests/test_hotcorners.lua` from the
repository root. To remove the feature, remove the hot-corner `require` from
`hyprland.lua`, remove its manifest entry and installed module link, and reload.
