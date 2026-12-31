local M = {}

-- Converts only the text inside $...$ and $$...$$
local script = [==[
import re, sys
from pylatexenc.latex2text import LatexNodes2Text
from pylatexenc.latexencode import unicode_to_latex

def to_latex(s):
    out = unicode_to_latex(s)
    # Already in math mode, so \ensuremath{\alpha} can be plain \alpha
    out = re.sub(r'\\ensuremath\{(\\[A-Za-z]+)\}(?=[A-Za-z])', r'\1{}', out)
    return re.sub(r'\\ensuremath\{(\\[A-Za-z]+)\}', r'\1', out)

convert = LatexNodes2Text().latex_to_text if sys.argv[1] == 'to_unicode' else to_latex

def replace(m):
    try:
        return m[1] + convert(m[2]) + m[1]
    except Exception:
        return m[0]

text = sys.stdin.buffer.read().decode()
out = re.sub(r'(?<!\\)(\${1,2})(.*?)(?<!\\)\1', replace, text, flags=re.DOTALL)
sys.stdout.buffer.write(out.encode())
]==]

-- Range of the current visual selection, as nvim_buf_set_text() arguments
local function selection()
  local mode = vim.fn.mode()
  if mode ~= 'v' and mode ~= 'V' then
    return
  end
  local first, last = vim.fn.getpos 'v', vim.fn.getpos '.'
  if first[2] > last[2] or (first[2] == last[2] and first[3] > last[3]) then
    first, last = last, first
  end

  local last_line = vim.fn.getline(last[2])
  if mode == 'V' then
    return first[2] - 1, 0, last[2] - 1, #last_line
  end
  local end_col = math.min(last[3], #last_line)
  if end_col > 0 then
    -- include every byte of a multi-byte final character
    end_col = end_col + vim.str_utf_end(last_line, end_col)
  end
  return first[2] - 1, first[3] - 1, last[2] - 1, end_col
end

local function convert(direction)
  local srow, scol, erow, ecol = selection()
  if not srow then
    vim.notify('Select text with v or V first', vim.log.levels.WARN)
    return
  end
  vim.cmd.normal { '\27', bang = true } -- leave visual mode

  local input = table.concat(vim.api.nvim_buf_get_text(0, srow, scol, erow, ecol, {}), '\n')
  -- -P keeps the current directory off Python's import path
  local result = vim.system({ 'python3', '-P', '-c', script, direction }, { text = true, stdin = input }):wait()
  if result.code ~= 0 then
    vim.notify('LaTeX conversion failed:\n' .. result.stderr, vim.log.levels.ERROR)
    return
  end
  vim.api.nvim_buf_set_text(0, srow, scol, erow, ecol, vim.split(result.stdout, '\n', { plain = true }))
end

function M.latex_to_unicode()
  convert 'to_unicode'
end

function M.unicode_to_latex()
  convert 'to_latex'
end

return M
