-- Ported from ~/.config/alacritty/alacritty.toml
local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

-- Font
config.font = wezterm.font('Hack Nerd Font', { weight = 'Regular' })
config.font_size = 16
config.adjust_window_size_when_changing_font_size = false

-- Tokyo Night
config.colors = {
  background = '#1a1b26',
  foreground = '#c0caf5',
  ansi = {
    '#15161e', '#f7768e', '#9ece6a', '#e0af68',
    '#7aa2f7', '#bb9af7', '#7dcfff', '#a9b1d6',
  },
  brights = {
    '#414868', '#ff899d', '#9fe044', '#faba4a',
    '#8db0ff', '#c7a9ff', '#a4daff', '#c0caf5',
  },
}
config.bold_brightens_ansi_colors = 'No'
config.force_reverse_video_cursor = true

-- Behave like Alacritty: bare window, silent bell, no close prompt
config.window_padding = { left = 0, right = 0, top = 0, bottom = 0 }
config.window_decorations = 'NONE'
config.hide_tab_bar_if_only_one_tab = true
config.window_close_confirmation = 'NeverPrompt'
config.audible_bell = 'Disabled'
config.scrollback_lines = 10000
config.check_for_updates = false

config.keys = {
  -- Vim mode
  { key = 'phys:Space', mods = 'CTRL|SHIFT', action = act.ActivateCopyMode },
  -- WezTerm uses this for fullscreen; let programs have it, as Alacritty does
  { key = 'Enter', mods = 'ALT', action = act.DisableDefaultAssignment },
}

-- Vim mode keys: WezTerm's defaults, adjusted to match Alacritty.
-- Later entries override earlier ones.
if wezterm.gui then
  local tables = wezterm.gui.default_key_tables()
  local function add(tbl, key, mods, action)
    table.insert(tbl, { key = key, mods = mods, action = action })
  end

  local copy = tables.copy_mode
  local close = act.Multiple { 'ScrollToBottom', { CopyMode = 'Close' } }
  local search = act.Multiple { { CopyMode = 'ClearPattern' }, { CopyMode = 'EditPattern' } }
  add(copy, 'phys:Space', 'CTRL|SHIFT', close)
  add(copy, 'i', 'NONE', close)
  add(copy, 'Escape', 'NONE', act.CopyMode 'ClearSelectionMode')
  add(copy, 'y', 'NONE', act.Multiple {
    { CopyTo = 'Clipboard' },
    { CopyMode = 'ClearSelectionMode' },
  })
  add(copy, '/', 'NONE', search)
  add(copy, 'n', 'NONE', act.CopyMode 'NextMatch')
  add(copy, 'N', 'NONE', act.CopyMode 'PriorMatch')
  add(copy, 'N', 'SHIFT', act.CopyMode 'PriorMatch')

  -- Enter keeps the search and returns to vim mode, where n/N step through it
  add(tables.search_mode, 'Enter', 'NONE', act.CopyMode 'AcceptPattern')

  config.key_tables = tables
end

-- Mouse selection goes to the primary selection only (middle-click paste),
-- so it doesn't overwrite Ctrl+V or fill the clipboard history.
config.mouse_bindings = {
  {
    event = { Up = { streak = 1, button = 'Left' } },
    mods = 'NONE',
    action = act.CompleteSelectionOrOpenLinkAtMouseCursor 'PrimarySelection',
  },
  {
    event = { Up = { streak = 2, button = 'Left' } },
    mods = 'NONE',
    action = act.CompleteSelection 'PrimarySelection',
  },
  {
    event = { Up = { streak = 3, button = 'Left' } },
    mods = 'NONE',
    action = act.CompleteSelection 'PrimarySelection',
  },
}

return config
