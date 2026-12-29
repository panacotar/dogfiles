-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Open Codex desktop instead of the default ChatGPT webapp.
hl.unbind("SUPER + SHIFT + A")
o.bind("SUPER + SHIFT + A", "Codex desktop", { launch = "codex-desktop" })

hl.unbind("SUPER + F")
hl.unbind("SUPER + ALT + F")
o.bind("SUPER + F", "Maximize window", hl.dsp.window.fullscreen({ mode = "maximized" }))
o.bind("SUPER + ALT + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

-- Keep the recent-window order fixed until Alt is released.
do
  local order
  local selected

  local function can_switch_to(window)
    return window and window.mapped and not window.hidden
  end

  local function cycle_windows(step)
    local active = hl.get_active_window()
    if not order or not active or active.address ~= order[selected] then
      local windows = {}
      local active_workspace = active and active.workspace
      for _, window in ipairs(hl.get_windows()) do
        local workspace = window.workspace
        if can_switch_to(window) and workspace
            and (not workspace.special or (active_workspace and workspace.id == active_workspace.id)) then
          windows[#windows + 1] = {
            address = window.address,
            rank = window.focus_history_id >= 0 and window.focus_history_id or math.huge,
          }
        end
      end
      table.sort(windows, function(a, b) return a.rank < b.rank end)

      order = {}
      selected = step > 0 and 0 or 1
      for i, window in ipairs(windows) do
        order[i] = window.address
        if active and active.address == window.address then
          selected = i
        end
      end
    end

    for offset = 1, #order do
      local index = (selected - 1 + step * offset) % #order + 1
      local target = hl.get_window("address:" .. order[index])
      if can_switch_to(target) then
        selected = index
        hl.dispatch(hl.dsp.focus({ window = target }))
        hl.dispatch(hl.dsp.window.bring_to_top())
        return
      end
    end
  end

  local function end_cycle()
    order = nil
  end

  -- o.rebind("ALT + GRAVE", "Cycle recent windows", function() cycle_windows(1) end)
  o.rebind("ALT + SHIFT + GRAVE", "Cycle recent windows backward", function() cycle_windows(-1) end)
  -- Observe release even after Tab or Shift has been pressed, without consuming Alt.
  local release = { release = true, transparent = true, ignore_mods = true, non_consuming = true }
  hl.bind("ALT + Alt_L", end_cycle, release)
  hl.bind("ALT + Alt_R", end_cycle, release)
end

-- Older Omarchy releases need explicit current-monitor workspace bindings.
if not o.workspaces then
  for workspace = 1, 10 do
    local key = "SUPER + code:" .. tostring(workspace + 9)
    o.rebind(key, "Switch to workspace " .. workspace .. " on current monitor",
      hl.dsp.focus({ workspace = tostring(workspace), on_current_monitor = true }))
  end

  for _, binding in ipairs({
    { "SUPER + TAB", "e+1", "Next workspace on current monitor" },
    { "SUPER + SHIFT + TAB", "e-1", "Previous workspace on current monitor" },
    { "SUPER + CTRL + TAB", "previous", "Former workspace on current monitor" },
    { "SUPER + mouse_down", "e+1", "Scroll workspace forward on current monitor" },
    { "SUPER + mouse_up", "e-1", "Scroll workspace backward on current monitor" },
  }) do
    o.rebind(binding[1], binding[3],
      hl.dsp.focus({ workspace = binding[2], on_current_monitor = true }))
  end
end

-- Use the visual switcher when its Omarchy plugin is installed.
local paths = require("default.hypr.paths")
local switcher = io.open(paths.config_home .. "/omarchy/plugins/vbrosseau.alttab/manifest.json", "r")
if switcher then
  switcher:close()
  o.rebind("ALT + TAB", "Alt-Tab switcher", hl.dsp.global("omarchy-alttab:next"), { repeating = true })
  o.rebind("ALT + SHIFT + TAB", "Alt-Tab switcher (reverse)", hl.dsp.global("omarchy-alttab:prev"), { repeating = true })

  hl.define_submap("alttab", function()
    hl.bind("ESCAPE", hl.dsp.submap("reset"), { non_consuming = true, ignore_mods = true })
  end)

  hl.layer_rule({ match = { namespace = "omarchy-alttab" }, no_anim = true })
end

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.bind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end
