-- Completion and snippets
return {
  { -- Neovim API completion for Lua config files
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {},
  },
  { -- Completion
    'hrsh7th/nvim-cmp',
    event = 'InsertEnter',
    dependencies = {
      'hrsh7th/cmp-buffer',
      'hrsh7th/cmp-path',
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-nvim-lua',
      'saadparwaiz1/cmp_luasnip',
      'L3MON4D3/LuaSnip',
    },
    opts = function()
      local cmp = require 'cmp'
      local luasnip = require 'luasnip'

      -- Tab / S-Tab: move through the menu, otherwise jump between snippet fields
      local function jump(dir, select)
        return cmp.mapping(function(fallback)
          -- In LaTeX, Tab expands a snippet unless you are already picking from the menu
          if cmp.visible() and cmp.get_selected_entry() then
            select()
          elseif dir == 1 and vim.bo.filetype == 'tex' and luasnip.expandable() then
            luasnip.expand()
          elseif cmp.visible() then
            select()
          elseif luasnip.locally_jumpable(dir) then
            luasnip.jump(dir)
          else
            fallback()
          end
        end, { 'i', 's' })
      end

      return {
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = {
          ['<Tab>'] = jump(1, cmp.select_next_item),
          ['<S-Tab>'] = jump(-1, cmp.select_prev_item),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
          -- Only confirm an item you picked, so Enter still makes a new line
          ['<CR>'] = cmp.mapping.confirm { select = false },
        },
        sources = cmp.config.sources({
          { name = 'lazydev', group_index = 0 },
          { name = 'nvim_lsp' },
          { name = 'nvim_lua' },
          { name = 'luasnip' },
          { name = 'path', option = { label_trailing_slash = true } },
        }, {
          { name = 'buffer' },
        }),
      }
    end,
  },
  { -- Snippet engine

    'L3MON4D3/LuaSnip',
    version = '2.*',
    build = (function()
      if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
        return
      end
      return 'make install_jsregexp'
    end)(),
    dependencies = {
      {
        'rafamadriz/friendly-snippets',
        config = function()
          require('luasnip.loaders.from_vscode').lazy_load()
        end,
      },
    },
    opts = {
      -- Optional: you can enable autosnippets and other globals here
      enable_autosnippets = true,
      update_events = 'TextChanged,TextChangedI',
      -- Visual-mode Tab keeps the selection for snippets that wrap it
      store_selection_keys = '<Tab>',
    },
    config = function(_, opts)
      require('luasnip').config.set_config(opts)

      -- Optional: load from `~/.config/nvim/snippets` if you use custom Lua snippets
      require('luasnip.loaders.from_lua').lazy_load { paths = vim.fn.stdpath 'config' .. '/snippets' }
    end,
  },
}
