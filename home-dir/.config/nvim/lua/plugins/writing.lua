-- Writing: LaTeX and prose

return {
  {
    'lervag/vimtex',
    lazy = false, -- VimTeX loads itself by filetype; lazy-loading it breaks inverse search
    init = function()
      vim.g.vimtex_view_method = require('settings').pdf_viewer
      vim.g.vimtex_compiler_latexmk = { continuous = 1 }
      vim.g.vimtex_quickfix_ignore_filters = { [[Warning:]] } -- hide warnings
      vim.g.vimtex_quickfix_mode = 0 -- don't open quickfix on build; use :VimtexErrors
      vim.g.vimtex_log_ignore = { 'Underfull', 'Overfull', 'specifier changed to', 'Token not allowed in a PDF string' }
      -- Leave indentation alone
      vim.g.vimtex_indent_enabled = 0
      vim.g.tex_indent_items = 0
      vim.g.tex_indent_brace = 0
      vim.g.tex_flavor = 'latex'
      vim.g.vimtex_syntax_enabled = 1
      vim.g.vimtex_syntax_conceal = {
        accents = 1,
        ligatures = 1,
        cites = 1,
        fancy = 1,
        greek = 1,
        math_bounds = 1,
        math_delimiters = 1,
        math_fracs = 1,
        math_super_sub = 1,
        math_symbols = 1,
        sections = 1,
        styles = 1,
      }
    end,
    keys = {
      { '<leader>ll', '<cmd>VimtexCompile<cr>', desc = 'Compile LaTeX', ft = 'tex' },
      { '<leader>lv', '<cmd>VimtexView<cr>', desc = 'View PDF', ft = 'tex' },
    },
  },

  { -- Soft wrapping and prose-friendly motions, on for writing filetypes
    'preservim/vim-pencil',
    init = function()
      vim.g['pencil#wrapModeDefault'] = 'soft'
      -- Keep our conceal settings; pencil would otherwise hide more markup
      vim.g['pencil#conceallevel'] = 2
      vim.g['pencil#concealcursor'] = 'nc'

      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('config-pencil', { clear = true }),
        pattern = { 'markdown', 'tex', 'text', 'rmd' },
        callback = function()
          vim.fn['pencil#init'] { wrap = 'soft' }
          -- pencil also maps these in select mode, where they must type over snippet placeholders
          for _, key in ipairs { 'j', 'k', 'gj', 'gk' } do
            vim.cmd('silent! sunmap <buffer> ' .. key)
          end
        end,
      })
    end,
  },
}
