local wezterm = require("wezterm")
local act = wezterm.action
local config = wezterm.config_builder()
local TAB_STRIP = "#1f1d30"  -- solid, a shade darker than the Rose Pine Moon base so the tabs stand out

-- Rose Pine Moon, with brighter grey so muted text stays readable on a see-through background
local scheme = wezterm.color.get_builtin_schemes()["rose-pine-moon"]
scheme.brights[1] = "#908caa"
scheme.tab_bar = { background = TAB_STRIP }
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
config.hide_tab_bar_if_only_one_tab = true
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

-- Tab bar: arrow-shaped tabs, like the tab_bar_style example in the WezTerm docs, in Rose Pine colors
config.use_fancy_tab_bar = false
config.show_new_tab_button_in_tab_bar = false
config.tab_max_width = 32

local tab_colors = {
  active   = { bg = "#393552", fg = "#e0def4" },
  hover    = { bg = "#44415a", fg = "#e0def4" },
  inactive = { bg = "#2a273f", fg = "#908caa" },
}

-- Name a tab after its program, or after its folder when it's just a shell
local function tab_name(tab)
  if tab.tab_title ~= "" then return tab.tab_title end  -- set via `wezterm cli set-tab-title`
  local pane = tab.active_pane
  local path = pane.foreground_process_name or ""
  if path:find("/claude/versions/") then return "claude" end  -- Claude Code's binary is named after its version
  local proc = path:match("([^/]+)$")
  if not proc then return pane.title end
  if proc == "zsh" or proc == "bash" or proc == "fish" then
    local cwd = pane.current_working_dir
    local dir = (cwd and (type(cwd) == "string" and cwd or cwd.file_path) or ""):gsub("/$", "")
    if dir:sub(-#wezterm.home_dir) == wezterm.home_dir then return "~" end
    return dir:match("([^/]+)$") or proc
  end
  return proc
end

wezterm.on("format-tab-title", function(tab, _, _, _, hover, max_width)
  local c = tab.is_active and tab_colors.active or hover and tab_colors.hover or tab_colors.inactive
  -- max_width shrinks when many tabs are open; 4 cells go to the arrows and padding
  local title = wezterm.truncate_right((tab.tab_index + 1) .. ": " .. tab_name(tab), math.max(max_width - 4, 1))
  return {
    { Background = { Color = TAB_STRIP } },
    { Foreground = { Color = c.bg } },
    { Text = wezterm.nerdfonts.pl_right_hard_divider },
    { Background = { Color = c.bg } },
    { Foreground = { Color = c.fg } },
    { Text = " " .. title .. " " },
    { Background = { Color = TAB_STRIP } },
    { Foreground = { Color = c.bg } },
    { Text = wezterm.nerdfonts.pl_left_hard_divider },
  }
end)

-- Panes (Cmd+T new tab and Cmd+1..9 switch tab are built in)
config.keys = {
  { key = "d", mods = "CMD",       action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
  { key = "d", mods = "CMD|SHIFT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
  { key = "w", mods = "CMD",       action = act.CloseCurrentPane({ confirm = true }) },
  { key = "[", mods = "CMD",       action = act.ActivatePaneDirection("Prev") },
  { key = "]", mods = "CMD",       action = act.ActivatePaneDirection("Next") },
}

return config
