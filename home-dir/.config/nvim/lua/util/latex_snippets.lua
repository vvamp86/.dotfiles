-- Turns the short entries in snippets/tex.lua into LuaSnip snippets
local ls = require 'luasnip'
local rep = require('luasnip.extras').rep

local function in_math()
  return vim.fn['vimtex#syntax#in_mathzone']() == 1
end

local function in_comment()
  return vim.fn['vimtex#syntax#in_comment']() == 1
end

local function has_selection()
  return (pcall(vim.api.nvim_buf_get_var, 0, 'LUASNIP_SELECT_RAW'))
end

-- True when the text before the trigger ends in a command, e.g. "\be" before "ta"
local function inside_command(line, trigger)
  return line:sub(1, #line - #trigger):match '\\%a*$' ~= nil
end

-- Environment and label names are not maths, even inside a maths block
local function naming(line)
  return line:match '\\begin{%a*%*?$' or line:match '\\end{%a*%*?$' or line:match '\\label{[^}]*$'
end

local function lines(text)
  return vim.split(text, '\n', { plain = true })
end

-- "a $0 b ${1:x} $0" -> LuaSnip nodes
local function nodes(body)
  local out, seen, pos = {}, {}, 1
  local function text(s)
    if s ~= '' then
      table.insert(out, ls.text_node(lines(s)))
    end
  end
  while true do
    local start, stop, name, default
    for _, pattern in ipairs { '%${(VISUAL)}', '%${(%d):([^}]*)}', '%$(%d)' } do
      local s, e, a, b = body:find(pattern, pos)
      if s and (not start or s < start) then
        start, stop, name, default = s, e, a, b
      end
    end
    if not start then
      break
    end
    text(body:sub(pos, start - 1))
    if name == 'VISUAL' then
      table.insert(
        out,
        ls.function_node(function(_, snip)
          return snip.env.LS_SELECT_RAW
        end)
      )
    else
      local index = tonumber(name) + 1 -- LuaSnip's 0 is the final position
      if seen[index] then
        table.insert(out, rep(index))
      else
        seen[index] = true
        table.insert(out, ls.insert_node(index, default))
      end
    end
    pos = stop + 1
  end
  text(body:sub(pos))
  return out
end

local M = {}

-- entries -> snippets (expanded with Tab), autosnippets (expanded while typing)
local function build(entries)
  local snippets, autosnippets = {}, {}
  for _, entry in ipairs(entries) do
    local trigger, body, options = entry[1], entry[2], entry[3]
    local function has(flag)
      return options:find(flag, 1, true) ~= nil
    end
    local wraps_selection = body:find('${VISUAL}', 1, true) ~= nil
    local function condition(line)
      if in_comment() or naming(line) or (has 'm' and not in_math()) or (has 't' and in_math()) then
        return false
      end
      if wraps_selection and not has_selection() then
        return false
      end
      return not (trigger:match '^%a' and inside_command(line, trigger))
    end
    local snippet = ls.snippet({
      trig = trigger,
      wordTrig = has 'w',
      priority = 1000 + (entry.priority or 0) * 100 + #trigger,
    }, nodes(body), { condition = condition })
    table.insert(has 'A' and autosnippets or snippets, snippet)
  end
  return snippets, autosnippets
end

-- Returns add(lua_pattern, opts, fn(captures...)) for math-only pattern snippets
function M.pattern(list)
  return function(trigger, opts, fn)
    local function condition(line, matched, captures)
      -- patterns that start with a backslash are meant to follow one
      local partial = matched:sub(1, 1) ~= '\\' and inside_command(line, matched)
      if partial or naming(line) or not in_math() or in_comment() then
        return false
      end
      if opts.needs_before and #line == #matched then
        return false
      end
      return not opts.when or opts.when(unpack(captures)) == true
    end
    table.insert(
      list,
      ls.snippet({ trig = trigger, regTrig = true, wordTrig = false, priority = opts.priority }, {
        ls.function_node(function(_, snip)
          return fn(unpack(snip.captures))
        end),
      }, { condition = condition })
    )
  end
end

return setmetatable(M, {
  __call = function(_, entries)
    return build(entries)
  end,
})
