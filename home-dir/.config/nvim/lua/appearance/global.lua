-- Generated from catppuccin (dark). Do not edit;
-- change apps/nvim/ in the settings repo instead.
return {
  'sainnhe/gruvbox-material',
  lazy = false,
  priority = 1000,
  config = function()
    vim.o.background = 'dark'
    vim.g.gruvbox_material_colors_override = {
    bg_dim = { "#1e1e2e", "NONE" },
    bg0 = { "#0c0b19", "NONE" },
    bg1 = { "#1e1e2e", "NONE" },
    bg2 = { "#1e1e2e", "NONE" },
    bg3 = { "#2e2f41", "NONE" },
    bg4 = { "#2e2f41", "NONE" },
    bg5 = { "#404155", "NONE" },
    bg_statusline1 = { "#1e1e2e", "NONE" },
    bg_statusline2 = { "#272738", "NONE" },
    bg_statusline3 = { "#404155", "NONE" },
    bg_current_word = { "#272738", "NONE" },
    fg0 = { "#cdd6f4", "NONE" },
    fg1 = { "#bfc8e5", "NONE" },
    grey0 = { "#787d94", "NONE" },
    grey1 = { "#8e93ad", "NONE" },
    grey2 = { "#8e93ad", "NONE" },
    red = { "#ffb9ca", "NONE" },
    orange = { "#ffdecb", "NONE" },
    yellow = { "#ffffff", "NONE" },
    green = { "#d4ffd0", "NONE" },
    aqua = { "#caf7ff", "NONE" },
    blue = { "#bad5ff", "NONE" },
    purple = { "#e4cfff", "NONE" },
    bg_red = { "#ffb9ca", "NONE" },
    bg_green = { "#d4ffd0", "NONE" },
    bg_yellow = { "#ffffff", "NONE" },
    -- tinted backgrounds for selections and diffs
    bg_visual_red = { "#382c3b", "NONE" },
    bg_visual_yellow = { "#383745", "NONE" },
    bg_visual_green = { "#30383d", "NONE" },
    bg_visual_blue = { "#2c3044", "NONE" },
    bg_visual_purple = { "#332f44", "NONE" },
    bg_diff_red = { "#2b2232", "NONE" },
    bg_diff_green = { "#262b33", "NONE" },
    bg_diff_blue = { "#232538", "NONE" },
    }

    vim.o.termguicolors = true
    vim.g.gruvbox_material_background = 'hard'
    vim.g.gruvbox_material_foreground = 'original'
    vim.g.gruvbox_material_enable_italic = true
    vim.g.gruvbox_material_ui_contrast = 'high' -- optional, for sharper splits/borders

    -- Detect if in GUI (like Neovide) or terminal
    if vim.fn.has 'gui_running' == 1 or vim.g.neovide or vim.g.gonvim_running then
      -- GUI-specific settings
      vim.g.gruvbox_material_transparent_background = 1
    else
      -- Terminal-specific settings
      vim.g.gruvbox_material_transparent_background = 0
    end
    vim.cmd.colorscheme 'gruvbox-material'
  end,
}
