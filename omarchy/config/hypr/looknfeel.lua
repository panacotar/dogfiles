-- Change the default Omarchy look'n'feel.

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
-- hl.config({
--   general = {
--     -- No gaps between windows or borders.
--     gaps_in = 0,
--     gaps_out = 0,
--     border_size = 0,
--
--     -- Change to niri-like side-scrolling layout.
--     layout = "scrolling",
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
-- hl.config({
--   decoration = {
--     -- Use round window corners.
--     rounding = 8,
--
--     -- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
--     dim_inactive = true,
--     dim_strength = 0.15,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- hl.config({
--   animations = {
--     -- Disable all animations.
--     enabled = false,
--   },
-- })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- hl.config({
--   layout = {
--     -- Avoid overly wide single-window layouts on wide screens.
--     single_window_aspect_ratio = { 1, 1 },
--   },
-- })

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
-- hl.config({
--   scrolling = {
--     -- See only one column per screen instead of two.
--     column_width = 0.97,
--   },
-- })

-- Super + Shift + Backspace to toggle gaps
hl.config({
    general = {
        gaps_in = 2, -- spacing between tiles (default 5)
        gaps_out = 3, -- spacing around the screen edges (default 10)
        -- Floating is an Omarchy workspace mode, not a Hyprland tiled layout.
        -- The installer seeds its persistent default under XDG_STATE_HOME.
        layout = "dwindle",
    },
})

-- A focused maximized window should cover the other floating windows.
hl.on("window.active", function(window)
  if not window or not window.floating or window.fullscreen ~= 1 or not window.workspace then
    return
  end

  local windows = hl.get_workspace_windows(tostring(window.workspace.id))
  for i = #windows, 1, -1 do
    local other = windows[i]
    if other.address ~= window.address and other.mapped and not other.hidden
        and other.floating and not other.pinned and other.allowed_over_fullscreen then
      hl.dispatch(hl.dsp.window.alter_zorder({ window = other, mode = "bottom" }))
    end
  end
end)

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.
