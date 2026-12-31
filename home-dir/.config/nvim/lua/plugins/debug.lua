-- Debugger. Adapters are set up for whichever debuggers are installed (see util/tools.lua)
local function key(lhs, fn, desc)
  return { lhs, fn, desc = 'Debug: ' .. desc }
end

return {
  'mfussenegger/nvim-dap',
  dependencies = {
    'rcarriga/nvim-dap-ui',
    'nvim-neotest/nvim-nio',
    'leoluz/nvim-dap-go',
  },
  keys = {
    key('<F5>', function()
      require('dap').continue()
    end, 'Start/Continue'),
    key('<F1>', function()
      require('dap').step_into()
    end, 'Step Into'),
    key('<F2>', function()
      require('dap').step_over()
    end, 'Step Over'),
    key('<F3>', function()
      require('dap').step_out()
    end, 'Step Out'),
    key('<F7>', function()
      require('dapui').toggle()
    end, 'See last session result'),
    key('<leader>b', function()
      require('dap').toggle_breakpoint()
    end, 'Toggle Breakpoint'),
    key('<leader>B', function()
      require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
    end, 'Set Breakpoint'),
  },
  config = function()
    local dap = require 'dap'
    local dapui = require 'dapui'
    dapui.setup {
      icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
      controls = {
        icons = {
          pause = '⏸',
          play = '▶',
          step_into = '⏎',
          step_over = '⏭',
          step_out = '⏮',
          step_back = 'b',
          run_last = '▶▶',
          terminate = '⏹',
          disconnect = '⏏',
        },
      },
    }
    dap.listeners.after.event_initialized['dapui_config'] = dapui.open
    dap.listeners.before.event_terminated['dapui_config'] = dapui.close
    dap.listeners.before.event_exited['dapui_config'] = dapui.close

    -- How to set up each debugger named in util/tools.lua, given its filetypes
    local function native(command, args)
      return function(filetypes)
        dap.adapters[command] = { type = 'executable', command = command, args = args }
        for _, ft in ipairs(filetypes) do
          dap.configurations[ft] = {
            {
              type = command,
              request = 'launch',
              name = 'Launch executable',
              program = function()
                return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/', 'file')
              end,
              cwd = '${workspaceFolder}',
            },
          }
        end
      end
    end

    local setup = {
      ['lldb-dap'] = native('lldb-dap', {}),
      gdb = native('gdb', { '--interpreter=dap' }),
      dlv = function()
        require('dap-go').setup()
      end,
      debugpy = function()
        dap.adapters.python = { type = 'executable', command = 'python3', args = { '-P', '-m', 'debugpy.adapter' } }
        dap.configurations.python = {
          {
            type = 'python',
            request = 'launch',
            name = 'Launch file',
            program = '${file}',
            console = 'integratedTerminal',
            pythonPath = function()
              local venv = vim.env.VIRTUAL_ENV
              return venv and (venv .. '/bin/python') or vim.fn.exepath 'python3'
            end,
          },
        }
      end,
    }

    local tools = require 'util.tools'
    for _, language in ipairs(tools.languages) do
      local debugger = tools.debugger_for(language)
      if debugger then
        setup[debugger](language.ft)
      end
    end
  end,
}
