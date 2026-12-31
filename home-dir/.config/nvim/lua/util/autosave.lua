-- Saves .tex buffers every 30 seconds (per buffer, toggle with <leader>as),
-- and every modified file every 30 minutes
local M = {}

local function save(buf)
  local bo = vim.bo[buf]
  local usable = vim.api.nvim_buf_is_loaded(buf) and bo.buftype == '' and bo.modifiable and not bo.readonly
  if usable and bo.modified and vim.api.nvim_buf_get_name(buf) ~= '' then
    vim.api.nvim_buf_call(buf, function()
      vim.cmd 'silent! update'
    end)
  end
end

local function every(ms, wanted)
  vim.fn.timer_start(ms, function()
    -- Saving runs the whitespace cleanup, so never do it mid-typing
    if vim.api.nvim_get_mode().mode ~= 'n' then
      return
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if wanted(buf) then
        save(buf)
      end
    end
  end, { ['repeat'] = -1 })
end

function M.setup()
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('config-autosave', { clear = true }),
    pattern = 'tex',
    callback = function(args)
      vim.b[args.buf].autosave = true
    end,
  })

  local function toggle()
    vim.b.autosave = not vim.b.autosave
    vim.notify('Autosave ' .. (vim.b.autosave and 'on' or 'off') .. ' for this buffer')
  end
  vim.api.nvim_create_user_command('AutoSaveToggle', toggle, { desc = 'Toggle autosave for this buffer' })
  vim.keymap.set('n', '<leader>as', toggle, { desc = 'Toggle autosave' })

  every(30 * 1000, function(buf)
    return vim.b[buf].autosave == true
  end)
  every(30 * 60 * 1000, function()
    return true
  end)
end

return M
