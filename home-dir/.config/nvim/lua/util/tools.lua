-- The one list of per-language tools. LSP, debugger and :checkhealth all read it.
-- A tool is switched on when its program is installed.
--
--   lsp  server names from nvim-lspconfig; a nested list means "first one installed"
--   dap  debuggers in order of preference; each needs a setup in lua/plugins/debug.lua
local M = {}

M.languages = {
  { ft = { 'lua' }, lsp = { 'lua_ls' } },
  { ft = { 'nix' }, lsp = { { 'nixd', 'nil_ls' } } },
  { ft = { 'sh' }, lsp = { 'bashls' } },
  { ft = { 'python' }, lsp = { { 'basedpyright', 'pyright' }, 'ruff' }, dap = { 'debugpy' } },
  { ft = { 'c', 'cpp' }, lsp = { 'clangd' }, dap = { 'lldb-dap', 'gdb' } },
  { ft = { 'rust' }, lsp = { 'rust_analyzer' }, dap = { 'lldb-dap', 'gdb' } },
  { ft = { 'go' }, lsp = { 'gopls' }, dap = { 'dlv' } },
  { ft = { 'tex' }, lsp = { 'texlab' } },
  { ft = { 'markdown' }, lsp = { 'marksman' } },
  { ft = { 'r', 'rmd' }, lsp = { 'r_language_server' } },
  { ft = { 'javascript', 'typescript' }, lsp = { 'ts_ls' } },
  { ft = { 'json' }, lsp = { 'jsonls' } },
  { ft = { 'yaml' }, lsp = { 'yamlls' } },
}

-- Only needed where nvim-lspconfig doesn't name the program as a plain string
local programs = {
  ts_ls = 'typescript-language-server',
  jsonls = 'vscode-json-language-server',
  yamlls = 'yaml-language-server',
}

local function has(exe)
  return vim.fn.executable(exe) == 1
end

local function python_has(module)
  return has 'python3' and vim.system({ 'python3', '-P', '-c', 'import ' .. module }):wait().code == 0
end

local function server_installed(name)
  -- The R server is an R package, so ask R (takes a moment if R is installed)
  if name == 'r_language_server' then
    local check = 'quit(status = !requireNamespace("languageserver", quietly = TRUE))'
    return has 'Rscript' and vim.system({ 'Rscript', '-e', check }):wait().code == 0
  end
  local program = programs[name]
  if not program then
    local cmd = (vim.lsp.config[name] or {}).cmd
    program = type(cmd) == 'table' and cmd[1] or nil
  end
  return program ~= nil and has(program)
end

local function debugger_installed(name)
  if name == 'debugpy' then
    return python_has 'debugpy'
  end
  return has(name)
end

local function first(names, installed)
  for _, name in ipairs(names) do
    if installed(name) then
      return name
    end
  end
end

-- Installed servers for one row of M.languages
function M.servers_for(language)
  local found = {}
  for _, entry in ipairs(language.lsp or {}) do
    local name = first(type(entry) == 'table' and entry or { entry }, server_installed)
    if name then
      table.insert(found, name)
    end
  end
  return found
end

-- Preferred installed debugger for one row of M.languages, or nil
function M.debugger_for(language)
  return first(language.dap or {}, debugger_installed)
end

return M
