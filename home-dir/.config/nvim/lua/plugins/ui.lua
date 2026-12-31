-- Interface: file tree, tabs, popups, colors
return {
  { -- File tree
    'nvim-tree/nvim-tree.lua',
    lazy = false, -- needed to take over directory buffers at startup
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    keys = {
      { 'o', '<cmd>NvimTreeToggle<CR>', desc = 'Toggle file tree', silent = true },
    },
    opts = {
      sync_root_with_cwd = true,
      respect_buf_cwd = true,
      view = { width = 30, side = 'left', preserve_window_proportions = true },
      renderer = { group_empty = true },
      filters = { dotfiles = false },
      update_focused_file = { enable = true, update_cwd = true },
      hijack_directories = { enable = true, auto_open = true },
    },
  },
  { -- Tab line
    'akinsho/bufferline.nvim',
    lazy = false,
    version = '*',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    keys = {
      { '<Tab>', '<Cmd>BufferLineCycleNext<CR>', desc = 'Next tab', silent = true },
      { '<S-Tab>', '<Cmd>BufferLineCyclePrev<CR>', desc = 'Previous tab', silent = true },
    },
    opts = {
      options = {
        mode = 'tabs',
        numbers = 'none',
        diagnostics = 'nvim_lsp',
        close_command = 'bdelete! %d',
        right_mouse_command = 'bdelete! %d',
        left_mouse_command = 'buffer %d',
        buffer_close_icon = '',
        modified_icon = '●',
        close_icon = '',
        show_close_icon = false,
        show_buffer_close_icons = false,
        show_tab_indicators = true,
        always_show_bufferline = true,
        separator_style = 'slope', -- "thin" | "thick" | "slant"
        offsets = {
          { filetype = 'NvimTree', text = 'File Explorer', highlight = 'Directory', separator = true },
        },
      },
    },
  },
  { -- Pending keybind popup

    'folke/which-key.nvim',
    event = 'VimEnter', -- Sets the loading event to 'VimEnter'
    opts = {
      -- delay between pressing a key and opening which-key (milliseconds)
      -- this setting is independent of vim.o.timeoutlen
      delay = 0,
      icons = {
        -- set icon mappings to true if you have a Nerd Font
        mappings = vim.g.have_nerd_font,
        -- If you are using a Nerd Font: set icons.keys to an empty table which will use the
        -- default which-key.nvim defined Nerd Font icons, otherwise define a string table
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ',
          Down = '<Down> ',
          Left = '<Left> ',
          Right = '<Right> ',
          C = '<C-…> ',
          M = '<M-…> ',
          D = '<D-…> ',
          S = '<S-…> ',
          CR = '<CR> ',
          Esc = '<Esc> ',
          ScrollWheelDown = '<ScrollWheelDown> ',
          ScrollWheelUp = '<ScrollWheelUp> ',
          NL = '<NL> ',
          BS = '<BS> ',
          Space = '<Space> ',
          Tab = '<Tab> ',
          F1 = '<F1>',
          F2 = '<F2>',
          F3 = '<F3>',
          F4 = '<F4>',
          F5 = '<F5>',
          F6 = '<F6>',
          F7 = '<F7>',
          F8 = '<F8>',
          F9 = '<F9>',
          F10 = '<F10>',
          F11 = '<F11>',
          F12 = '<F12>',
        },
      },

      -- Document existing key chains
      spec = {
        { '<leader>s', group = '[S]earch' },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
      },
    },
  },
  { -- Highlight TODO, NOTE, etc. in comments
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false },
  },
  { -- Indentation guides
    'lukas-reineke/indent-blankline.nvim',
    main = 'ibl',
    opts = {},
  },
  { -- Show color codes in their color

    'NvChad/nvim-colorizer.lua',
    config = function()
      require('colorizer').setup {
        filetypes = { '*' }, -- Enable for all filetypes
        user_default_options = {
          RGB = true,
          RRGGBB = true,
          names = true,
          css = true,
          css_fn = true,
          mode = 'background', -- "foreground" or "virtualtext"
          tailwind = true,
        },
      }
    end,
  },
}
