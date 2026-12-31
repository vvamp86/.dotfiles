-- Editing behaviour: textobjects, pairs, cursors, indentation, statusline
return {
  { -- Textobjects, surround and statusline
    'echasnovski/mini.nvim',
    config = function()
      -- va) yinq ci'
      require('mini.ai').setup { n_lines = 500 }

      -- saiw) add, sd' delete, sr)' replace
      require('mini.surround').setup()

      -- Extra surroundings in .tex files (environments and maths are VimTeX's: cse, dse, cs$, ds$)
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('config-tex-surround', { clear = true }),
        pattern = 'tex',
        callback = function(args)
          local function command(name)
            return {
              input = { '\\' .. name .. '%b{}', '^.-{().*()}$' },
              output = { left = '\\' .. name .. '{', right = '}' },
            }
          end
          vim.b[args.buf].minisurround_config = {
            custom_surroundings = {
              B = command 'textbf', -- b stays "any bracket"
              i = command 'textit',
              t = command 'texttt',
              u = command 'underline',
              q = { input = { "``.-''", '^..().*()..$' }, output = { left = '``', right = "''" } },
              Q = { input = { "`.-'", '^.().*().$' }, output = { left = '`', right = "'" } },
            },
          }
        end,
      })

      local statusline = require 'mini.statusline'
      statusline.setup { use_icons = vim.g.have_nerd_font }
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function()
        return '%2l:%-2v' -- LINE:COLUMN
      end
    end,
  },
  { 'windwp/nvim-autopairs', event = 'InsertEnter', opts = {} },
  { 'mg979/vim-visual-multi' }, -- multiple cursors
  { -- Yank history: cycle with [y ]y after pasting, or search it with <leader>sy
    'gbprod/yanky.nvim',
    event = 'VeryLazy',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    keys = {
      { 'y', '<Plug>(YankyYank)', mode = { 'n', 'x' }, desc = 'Yank' },
      { 'p', '<Plug>(YankyPutAfter)', mode = { 'n', 'x' }, desc = 'Put after' },
      { 'P', '<Plug>(YankyPutBefore)', mode = { 'n', 'x' }, desc = 'Put before' },
      { 'gp', '<Plug>(YankyGPutAfter)', mode = { 'n', 'x' }, desc = 'Put after, cursor after' },
      { 'gP', '<Plug>(YankyGPutBefore)', mode = { 'n', 'x' }, desc = 'Put before, cursor after' },
      { '[y', '<Plug>(YankyPreviousEntry)', desc = 'Older yank' },
      { ']y', '<Plug>(YankyNextEntry)', desc = 'Newer yank' },
      { '<leader>sy', '<cmd>Telescope yank_history<cr>', desc = '[S]earch [Y]ank history' },
    },
    config = function()
      require('yanky').setup {
        ring = { history_length = 50, storage = 'memory', ignore_registers = { '_' } },
        -- autocmds.lua already highlights yanks
        highlight = { on_put = true, on_yank = false, timer = 150 },
        preserve_cursor_position = { enabled = true },
      }
      require('telescope').load_extension 'yank_history'
    end,
  },
  { 'tpope/vim-sleuth' }, -- detect indentation from the file
}
