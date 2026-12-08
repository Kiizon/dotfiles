local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder()

-- Rose Pine Moon, with brighter grey so muted text stays readable on a see-through background
local scheme = wezterm.color.get_builtin_schemes()["rose-pine-moon"]
scheme.brights[1] = "#908caa"
config.color_schemes = { ["rose-pine-moon+"] = scheme }
config.color_scheme = "rose-pine-moon+"

config.font_dirs = { wezterm.home_dir .. "/Library/Fonts" }
config.font = wezterm.font("Hack Nerd Font")
config.font_size = 17.0
config.max_fps = 120
config.default_cursor_style = "BlinkingBar"
config.cursor_blink_rate = 500
config.cursor_blink_ease_in = "Constant"
config.cursor_blink_ease_out = "Constant"

config.window_decorations = "RESIZE"  -- no title bar
config.window_background_opacity = 0.8
config.macos_window_background_blur = 50
config.inactive_pane_hsb = { saturation = 0.0, brightness = 0.5 }

-- Fade windows you're not using; go solid in fullscreen (nothing behind it to see)
local function update_look(window)
  local opacity, text = nil, nil
  if window:get_dimensions().is_full_screen then
    opacity = 1.0
  elseif not window:is_focused() then
    opacity = 0.62
    text = { hue = 1.0, saturation = 0.25, brightness = 0.45 }
  end
  local overrides = window:get_config_overrides() or {}
  if overrides.window_background_opacity == opacity then return end  -- avoid needless reloads
  overrides.window_background_opacity = opacity
  overrides.foreground_text_hsb = text
  window:set_config_overrides(overrides)
end
wezterm.on("window-focus-changed", update_look)
wezterm.on("window-resized", update_look)

-- Panes (Cmd+T new tab and Cmd+1..9 switch tab are built in)
config.keys = {
  { key = "d", mods = "CMD",       action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "d", mods = "CMD|SHIFT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  { key = "w", mods = "CMD",       action = act.CloseCurrentPane({ confirm = true }) },
  { key = "[", mods = "CMD",       action = act.ActivatePaneDirection("Prev") },
  { key = "]", mods = "CMD",       action = act.ActivatePaneDirection("Next") },
}

return config
