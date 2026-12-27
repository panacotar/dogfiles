-- Hyprland display scale is per output. GDK_SCALE is shared by GTK apps
-- and takes effect when the app starts.
local omarchy_gdk_scale = 2
hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))

-- Saved Omarchy panel choices take precedence over the output rules below.
-- Set omarchy_monitor_panel_settings = false to use only these rules.
-- Display layout: Samsung external on the left, laptop on the right.
-- Keep a fallback for other displays.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 2 })

-- At scale 1.5, the external display is 2560 logical pixels wide.
-- Keep the laptop at the origin so it also works when used on its own.
hl.monitor({ output = "HDMI-A-2", mode = "3840x2160@30", position = "-2560x0", scale = 1.5 })
hl.monitor({ output = "eDP-1", mode = "1920x1080@60.02", position = "0x0", scale = 1.5 })

-- Use the external display as the main screen when connected.
hl.workspace_rule({ workspace = "1", monitor = "HDMI-A-2", default = true })
hl.config({ cursor = { default_monitor = "HDMI-A-2", no_warps = true, warp_on_change_workspace = 0 } })
hl.on("hyprland.start", function()
    if hl.get_monitor("HDMI-A-2") then
        hl.dispatch(hl.dsp.focus({ monitor = "HDMI-A-2" }))
    end
end)
