-- Run with :checkhealth config
local check_version = function()
  local verstr = tostring(vim.version())
  if not vim.version.ge then
    vim.health.error(string.format("Neovim out of date: '%s'. Upgrade to latest stable or nightly", verstr))
    return
  end

  if vim.version.ge(vim.version(), '0.10-dev') then
    vim.health.ok(string.format("Neovim version is: '%s'", verstr))
  else
    vim.health.error(string.format("Neovim out of date: '%s'. Upgrade to latest stable or nightly", verstr))
  end
end

local check_external_reqs = function()
  -- Basic utils: `git`, `make`, `unzip`
  for _, exe in ipairs { 'git', 'make', 'cc', 'unzip', 'rg', 'fd', 'tree-sitter', 'python3', 'latexmk', require('settings').pdf_viewer } do
    local is_executable = vim.fn.executable(exe) == 1
    if is_executable then
      vim.health.ok(string.format("Found executable: '%s'", exe))
    else
      vim.health.warn(string.format("Could not find executable: '%s'", exe))
    end
  end

  local tools = require 'util.tools'
  for _, language in ipairs(tools.languages) do
    local servers = table.concat(tools.servers_for(language), ', ')
    local line = ('%s: server %s'):format(table.concat(language.ft, '/'), servers ~= '' and servers or 'none')
    if language.dap then
      line = line .. ', debugger ' .. (tools.debugger_for(language) or 'none')
    end
    vim.health.info(line)
  end

  if vim.system({ 'python3', '-P', '-c', 'import pylatexenc' }):wait().code == 0 then
    vim.health.ok 'Found Python module: pylatexenc'
  else
    vim.health.warn 'Missing Python module pylatexenc (needed for LaTeX <-> Unicode)'
  end
end

return {
  check = function()
    vim.health.start 'config'

    vim.health.info 'Warnings only matter for plugins and languages you use.'

    local uv = vim.uv or vim.loop
    vim.health.info('System Information: ' .. vim.inspect(uv.os_uname()))

    check_version()
    check_external_reqs()
  end,
}
