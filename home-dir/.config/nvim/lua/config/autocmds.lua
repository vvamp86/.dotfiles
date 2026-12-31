-- See `:help lua-guide-autocommands`
local function augroup(name)
  return vim.api.nvim_create_augroup('config-' .. name, { clear = true })
end

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = augroup 'highlight-yank',
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Strip trailing whitespace',
  group = augroup 'trim-whitespace',
  callback = function()
    -- Keep the cursor, view and last search where they were
    local view = vim.fn.winsaveview()
    vim.cmd [[keeppatterns %s/\s\+$//e]]
    vim.fn.winrestview(view)
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Convert tabs to spaces in files that indent with spaces',
  group = augroup 'retab',
  callback = function()
    local needs_tabs = vim.list_contains({ 'make', 'go', 'gitconfig', 'tsv' }, vim.bo.filetype)
    if vim.bo.expandtab and not needs_tabs and vim.bo.modifiable and vim.bo.buftype == '' then
      local view = vim.fn.winsaveview()
      vim.cmd 'retab'
      vim.fn.winrestview(view)
    end
  end,
})

-- Fold by indentation in these files, starting with everything open
vim.api.nvim_create_autocmd('FileType', {
  desc = 'Indent folding',
  group = augroup 'indent-folds',
  pattern = { 'tex', 'python', 'c', 'cpp', 'markdown' },
  callback = function()
    vim.opt_local.foldmethod = 'indent'
    vim.opt_local.foldlevel = 99
  end,
})

require('util.autosave').setup()
