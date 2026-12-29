-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")
require("hypr.hotcorners")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Blank the displays when Omarchy starts its screensaver.
hl.on("layer.opened", function(layer)
  if layer.namespace == "org.omarchy.screensaver" then
    hl.dispatch(hl.dsp.dpms({ action = "disable" }))
  end
end)

-- Use clear transparency for eligible apps and windows toggled transparent.
if not package.loaded["window-opaque"] and not package.loaded["window-glassy"] then
  o.window({ tag = "transparent-window" }, {
    opacity = "1 override 1 override",
    no_blur = true,
  })
end

-- Keep the existing floating window maximized when a new one opens.
do
  local maximized_on_open = {}

  hl.on("window.open_early", function(window)
    local workspace = window.workspace
    local maximized = workspace and workspace.fullscreen_window
    if maximized and maximized.address ~= window.address and maximized.floating and maximized.fullscreen == 1 then
      maximized_on_open[window.address] = maximized.address
    end
  end)

  local function restore_maximized(window, address)
    local workspace = window and window.workspace
    local maximized = hl.get_window("address:" .. address)
    if not workspace or workspace.has_fullscreen or not maximized or not maximized.mapped
        or not maximized.floating or maximized.fullscreen ~= 0
        or not maximized.workspace or maximized.workspace.id ~= workspace.id then
      return
    end

    local opened_with_focus = window.active and window.floating
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "set", window = maximized }))
    if opened_with_focus then
      hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = window }))
      if not window.active then
        hl.dispatch(hl.dsp.focus({ window = window }))
      end
    end
  end

  -- Run after Omarchy's default handler, which unmaximizes the existing window.
  hl.on("window.open", function(window)
    local address = maximized_on_open[window.address]
    maximized_on_open[window.address] = nil
    if not address or not window.workspace then
      return
    end

    if not window.workspace.has_fullscreen then
      restore_maximized(window, address)
      return
    end

    -- A second window from the same app may inherit maximized mode.
    local previous = hl.get_window("address:" .. address)
    if window.fullscreen == 1 and previous and window.class == previous.class
        and o.has_tag(window, "omarchy-floating-workspace") then
      local new_window = "address:" .. window.address
      hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized", action = "unset", window = window }))
      -- Let Omarchy float and place the new window after it leaves maximized mode.
      hl.timer(function()
        restore_maximized(hl.get_window(new_window), address)
      end, { type = "oneshot", timeout = 1 })
    end
  end)
end

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- Borderless games can cover the monitor without asking Hyprland for fullscreen.
-- Check after mapping so smaller launchers and dialogs keep their normal size.
local function fullscreen_game(window)
  if not window or not window.mapped or not window.floating or window.fullscreen ~= 0 then return end
  if not o.has_tag(window, "game") and not window.class:match("^War Thunder %(") then return end

  local monitor = window.monitor
  if not monitor then return end
  local width = math.floor(monitor.width / monitor.scale + 0.5)
  local height = math.floor(monitor.height / monitor.scale + 0.5)
  if window.size.x >= width and window.size.y >= height then
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "set", window = window }))
  end
end

local function check_game_on_open(window)
  if not window or not (o.has_tag(window, "game") or window.class:match("^War Thunder %(")) then return end
  local selector = "address:" .. window.address
  hl.timer(function() fullscreen_game(hl.get_window(selector)) end, { type = "oneshot", timeout = 350 })
end

hl.on("window.open", check_game_on_open)
hl.on("window.class", check_game_on_open)
