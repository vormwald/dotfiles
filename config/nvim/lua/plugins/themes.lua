return {
  { -- Tomorrow Night: the macOS fallback theme (see config/theme_fallback.lua).
    -- Loaded on demand by config.theme; Omarchy machines use the Omarchy theme.
    'deparr/tairiki.nvim',
    lazy = true,
    config = function()
      require('tairiki').setup {
        -- 'tomorrow' mirrors the original Tomorrow Night (bg #1d1f21), matching ghostty
        palette = 'tomorrow',
        default_dark = 'tomorrow',
      }
    end,
  },
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
      options = {
        theme = 'auto',
        component_separators = { left = '', right = '' },
        section_separators = { left = '', right = '' },
        globalstatus = true,
      },
      sections = {
        lualine_a = { 'mode' },
        lualine_b = { 'branch', 'diff', 'diagnostics' },
        lualine_c = { 'filename' },
        lualine_x = { 'encoding', 'fileformat', 'filetype' },
        lualine_y = { 'progress' },
        lualine_z = { 'location' },
      },
      inactive_sections = {
        lualine_a = {},
        lualine_b = {},
        lualine_c = { 'filename' },
        lualine_x = { 'location' },
        lualine_y = {},
        lualine_z = {},
      },
    },
  },
}
