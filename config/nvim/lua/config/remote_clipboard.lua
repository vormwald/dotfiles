-- Inside tmux, herdr, or SSH, a yank may need to reach a terminal on another
-- machine (`herdr --remote`, a tmux client over SSH), so every copy is also
-- sent as OSC 52. The local clipboard tool still handles copy and paste when
-- there is one, so other apps keep working; without one, paste asks the
-- terminal over OSC 52.
local M = {}

-- The local clipboard command, or nil over SSH or when there is none.
local function local_clipboard()
  if vim.env.SSH_TTY then
    return nil
  end
  if vim.fn.executable 'pbcopy' == 1 then
    return { copy = { 'pbcopy' }, paste = { 'pbpaste' } }
  end
  if vim.env.WAYLAND_DISPLAY and vim.fn.executable 'wl-copy' == 1 then
    return { copy = { 'wl-copy', '--type', 'text/plain' }, paste = { 'wl-paste', '--no-newline' } }
  end
end

function M.setup()
  if not (vim.env.TMUX or vim.env.SSH_TTY or vim.env.HERDR_PANE_ID) then
    return
  end

  local osc52 = require 'vim.ui.clipboard.osc52'
  local tool = local_clipboard()

  local function copy(register)
    local send = osc52.copy(register)
    return function(lines)
      if tool then
        vim.fn.system(tool.copy, lines)
      end
      send(lines)
    end
  end

  local function paste(register)
    if not tool then
      return osc52.paste(register)
    end
    return function()
      local lines = vim.fn.systemlist(tool.paste, '', 1)
      return vim.v.shell_error == 0 and lines or {}
    end
  end

  vim.g.clipboard = {
    name = 'RemoteClipboard',
    copy = { ['+'] = copy '+', ['*'] = copy '*' },
    paste = { ['+'] = paste '+', ['*'] = paste '*' },
    cache_enabled = 0,
  }
end

return M
