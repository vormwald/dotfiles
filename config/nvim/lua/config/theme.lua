local M = {}

local uv = vim.uv or vim.loop
local fallback_theme = vim.fn.stdpath 'config' .. '/lua/config/theme_fallback.lua'

-- Newer Omarchy keeps the current theme in ~/.local/state; older releases used ~/.config.
local omarchy_theme = vim.fn.expand '~/.local/state/omarchy/current/theme/neovim.lua'
if vim.fn.isdirectory(vim.fn.fnamemodify(omarchy_theme, ':h:h')) ~= 1 then
  omarchy_theme = vim.fn.expand '~/.config/omarchy/current/theme/neovim.lua'
end

local function theme_path()
  if vim.fn.filereadable(omarchy_theme) == 1 then
    return omarchy_theme
  end

  return fallback_theme
end

-- Omarchy's colors.toml says whether the theme is light or dark.
local function theme_background()
  local colors_toml = vim.fn.fnamemodify(omarchy_theme, ':h') .. '/colors.toml'
  if vim.fn.filereadable(colors_toml) ~= 1 then
    return nil
  end

  for _, line in ipairs(vim.fn.readfile(colors_toml)) do
    local mode = line:match '^mode%s*=%s*"(%a+)"'
    if mode then
      return mode
    end
  end
end

function M.current()
  local ok, theme = pcall(dofile, theme_path())
  if not ok or type(theme) ~= 'table' then
    vim.notify('Unable to load Neovim theme configuration', vim.log.levels.WARN)
    return require 'config.theme_fallback'
  end

  if theme.colorscheme then
    return theme
  end

  local selected = {}
  for _, spec in ipairs(theme) do
    if spec[1] == 'LazyVim/LazyVim' then
      selected.colorscheme = spec.opts and spec.opts.colorscheme
    elseif spec[1] then
      selected.plugin = spec.name or vim.fn.fnamemodify(spec[1], ':t')
      selected.plugin_spec = spec
    end
  end

  if not selected.colorscheme or not selected.plugin then
    vim.notify('Omarchy Neovim theme is incomplete; using fallback', vim.log.levels.WARN)
    return require 'config.theme_fallback'
  end

  return selected
end

-- Run the Omarchy theme spec's own setup, if it has one. Omarchy's specs aren't
-- registered with lazy.nvim, so lazy won't apply their config/opts itself.
local function configure_theme(theme)
  local spec = theme.plugin_spec
  if not spec then
    return
  end
  if spec.config then
    spec.config()
  elseif spec.opts then
    local module = spec.main or theme.plugin:gsub('%.nvim$', '')
    require(module).setup(spec.opts)
  end
end

function M.apply()
  local theme = M.current()
  local ok, lazy = pcall(require, 'lazy')
  if not ok then
    return
  end

  local loaded = pcall(lazy.load, { plugins = { theme.plugin }, wait = true })
  if not loaded then
    vim.notify('Theme plugin is not installed: ' .. theme.plugin, vim.log.levels.WARN)
    return
  end

  local background = theme_background()
  if background == 'light' or background == 'dark' then
    vim.o.background = background
  end

  local configured, err = pcall(configure_theme, theme)
  if not configured then
    vim.notify('Unable to configure theme: ' .. err, vim.log.levels.WARN)
    return
  end

  local applied, colorscheme_err = pcall(vim.cmd.colorscheme, theme.colorscheme)
  if not applied then
    vim.notify('Unable to apply colorscheme ' .. theme.colorscheme .. ': ' .. colorscheme_err, vim.log.levels.WARN)
  end
end

function M.setup()
  vim.schedule(M.apply)

  -- Omarchy atomically replaces the theme directory, so watch its stable parent.
  local directory = vim.fn.fnamemodify(omarchy_theme, ':h:h')
  if vim.fn.isdirectory(directory) ~= 1 then
    return
  end

  local timer = uv.new_timer()
  M.watcher = uv.new_fs_event()
  M.watcher:start(directory, {}, function()
    timer:stop()
    timer:start(100, 0, vim.schedule_wrap(M.apply))
  end)

  vim.api.nvim_create_autocmd('VimLeavePre', {
    once = true,
    callback = function()
      M.watcher:stop()
      M.watcher:close()
      timer:stop()
      timer:close()
    end,
  })
end

return M
