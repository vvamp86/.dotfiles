-- LaTeX snippets, in the style of a Latex Suite list.
--
--   { trigger, replacement, options, priority = n }
--   replacement: $0, $1 ... are tab stops in order, ${0:text} has default text,
--                a repeated number mirrors it, ${VISUAL} is the Tab-selected text
--   options:     m = math only, t = text only, A = expand while typing (else Tab),
--                w = only at the start of a word
--
-- Word triggers never fire straight after a backslash, so typing \sum or \beta
-- by hand is safe.

local ls = require 'luasnip'
local build = require 'util.latex_snippets'

local plain = {
  -- Text mode
  { 'mk', '$$0$', 'tAw' },
  { 'dm', '$$\n$0\n$$', 'tAw' },
  { 'beg', '\\begin{$0}\n$1\n\\end{$0}', 'Aw' },

  -- Greek letters
  { '@a', '\\alpha', 'mA' }, { '@b', '\\beta', 'mA' }, { '@g', '\\gamma', 'mA' }, { '@G', '\\Gamma', 'mA' },
  { '@d', '\\delta', 'mA' }, { '@D', '\\Delta', 'mA' }, { '@e', '\\epsilon', 'mA' }, { ':e', '\\varepsilon', 'mA' },
  { '@z', '\\zeta', 'mA' }, { '@t', '\\theta', 'mA' }, { '@T', '\\Theta', 'mA' }, { ':t', '\\vartheta', 'mA' },
  { '@i', '\\iota', 'mA' }, { '@k', '\\kappa', 'mA' }, { '@l', '\\lambda', 'mA' }, { '@L', '\\Lambda', 'mA' },
  { '@s', '\\sigma', 'mA' }, { '@S', '\\Sigma', 'mA' }, { '@u', '\\upsilon', 'mA' }, { '@U', '\\Upsilon', 'mA' },
  { '@o', '\\omega', 'mA' }, { '@O', '\\Omega', 'mA' }, { 'ome', '\\omega', 'mA' }, { 'Ome', '\\Omega', 'mA' },

  -- Text inside math
  { 'text', '\\text{$0}$1', 'mA' },

  -- Basic operations
  { 'sr', '^{2}', 'mA' },
  { 'cb', '^{3}', 'mA' },
  { 'rd', '^{$0}$1', 'mA' },
  { '_', '_{$0}$1', 'mA' },
  { 'sts', '_\\text{$0}', 'mA' },
  { 'sqrt', '\\sqrt{ $0 }$1', 'mA' },
  { 'squ', '\\square$1', 'mA' },
  { '//', '\\frac{$0}{$1}$2', 'mA' },
  { 'ee', 'e^{ $0 }$1', 'mA' },
  { 'invs', '^{-1}', 'mA' },
  { 'conj', '^{*}', 'mA' },
  { 'Re', '\\mathrm{Re}', 'mA' },
  { 'Im', '\\mathrm{Im}', 'mA' },
  { 'bf', '\\mathbf{$0}', 'mA' },
  { 'rm', '\\mathrm{$0}$1', 'mA' },
  { 'bb', '\\mathbb{$0}$1', 'mA' },
  { 'cal', '\\mathcal{$0}$1', 'mA' },
  { 'scr', '\\mathscr{$0}$1', 'mA' },
  { 'trace', '\\mathrm{Tr}', 'mA' },

  -- Accents
  { 'hat', '\\hat{$0}$1', 'mA' },
  { '+hat', '\\widehat{$0}$1', 'mA' },
  { 'bar', '\\bar{$0}$1', 'mA' },
  { 'dot', '\\dot{$0}$1', 'mA', priority = -1 },
  { 'ddot', '\\ddot{$0}$1', 'mA' },
  { 'cdot', '\\cdot', 'mA' },
  { 'tilde', '\\tilde{$0}$1', 'mA' },
  { 'und', '\\underline{$0}$1', 'mA' },
  { 'vec', '\\vec{$0}$1', 'mA' },

  -- Common subscripts
  { 'xnn', 'x_{n}', 'mA' }, { 'xii', 'x_{i}', 'mA' }, { 'xjj', 'x_{j}', 'mA' }, { 'xp1', 'x_{n+1}', 'mA' },
  { 'ynn', 'y_{n}', 'mA' }, { 'yii', 'y_{i}', 'mA' }, { 'yjj', 'y_{j}', 'mA' },

  -- Symbols
  { 'ooo', '\\infty', 'mA' },
  { 'sum', '\\sum', 'mA' },
  { 'prod', '\\prod', 'mA' },
  { '\\sum', '\\sum_{${0:i}=${1:1}}^{${2:N}} $3', 'm' },
  { '\\prod', '\\prod_{${0:i}=${1:1}}^{${2:N}} $3', 'm' },
  { 'lim', '\\lim_{ ${0:n} \\to ${1:\\infty} } $2', 'mA' },
  { '-+', '\\mp', 'mA' },
  { '...', '\\dots', 'mA' },
  { 'nabl', '\\nabla', 'mA' },
  { 'del', '\\nabla', 'mA' },
  { 'xx', '\\times', 'mA' },
  { '**', '\\cdot', 'mA' },
  { 'para', '\\parallel', 'mA' },

  -- Relations and arrows
  { '===', '\\equiv', 'mA' }, { '!=', '\\neq', 'mA' }, { '>=', '\\geq', 'mA' }, { '<=', '\\leq', 'mA' },
  { '>>', '\\gg', 'mA' }, { '<<', '\\ll', 'mA' }, { '+-', '\\pm ', 'mA' }, { 'simm', '\\sim', 'mA' },
  { 'sim=', '\\simeq', 'mA' }, { 'prop', '\\propto', 'mA' },
  { '<->', '\\leftrightarrow ', 'mA', priority = 1 }, { '->', '\\to', 'mA' }, { '!>', '\\mapsto', 'mA' },
  { '=>', '\\implies', 'mA' }, { '=<', '\\impliedby', 'mA' },

  -- Sets
  { 'and', '\\cap', 'mA' }, { 'orr', '\\cup', 'mA' }, { 'inn', '\\in', 'mA' }, { 'notin', '\\not\\in', 'mA' },
  { '\\\\\\', '\\setminus', 'mA' }, { 'sub=', '\\subseteq', 'mA' }, { 'sup=', '\\supseteq', 'mA' },
  { 'eset', '\\emptyset', 'mA' }, { 'set', '\\{ $0 \\}$1', 'mA' }, { 'e\\xi sts', '\\exists', 'mA', priority = 1 },
  { 'LL', '\\mathcal{L}', 'mA' }, { 'HH', '\\mathcal{H}', 'mA' }, { 'CC', '\\mathbb{C}', 'mA' },
  { 'RR', '\\mathbb{R}', 'mA' }, { 'ZZ', '\\mathbb{Z}', 'mA' }, { 'NN', '\\mathbb{N}', 'mA' },
  { 'PP', '\\mathbb{P}', 'mA' }, { 'EE', '\\mathbb{E}', 'mA' }, { 'VV', '\\mathbb{V}', 'mA' },
  { '\\mathbb{P}P', '\\mathcal{P}', 'mA' }, { '\\mathbb{E}E', '\\mathscr{E}', 'mA' },
  { '\\mathbb{C}C', '\\mathscr{C}', 'mA' },
  { 'cov', '\\mathbf{cov}', 'mA' }, { 'Corr', '\\mathbf{Corr}', 'mA' }, { 'Pr', '\\Pr', 'mA' },
  { 'Var', '\\mathbf{Var}', 'mA' }, { 'Bias', '\\mathbf{Bias}', 'mA' },

  -- Derivatives and integrals
  { 'par', '\\frac{ \\partial ${0:y} }{ \\partial ${1:x} } $2', 'm' },
  { 'ddt', '\\frac{d}{dt} ', 'mA' },
  { '\\int', '\\int $0 \\, d${1:x} $2', 'm' },
  { 'dint', '\\int_{${0:0}}^{${1:1}} $2 \\, d${3:x} $4', 'mA' },
  { 'oint', '\\oint', 'mA' },
  { 'iint', '\\iint', 'mA' },
  { 'iiint', '\\iiint', 'mA' },
  { 'oinf', '\\int_{0}^{\\infty} $0 \\, d${1:x} $2', 'mA' },
  { 'infi', '\\int_{-\\infty}^{\\infty} $0 \\, d${1:x} $2', 'mA' },
  { 'tayl', "${0:f}(${1:x} + ${2:h}) = ${0:f}(${1:x}) + ${0:f}'(${1:x})${2:h} + ${0:f}''(${1:x}) \\frac{${2:h}^{2}}{2!} + \\dots$3", 'mA' },

  -- Wrap a selection: select, press Tab, then type the letter
  { 'U', '\\underbrace{ ${VISUAL} }_{ $0 }', 'mA' },
  { 'O', '\\overbrace{ ${VISUAL} }^{ $0 }', 'mA' },
  { 'B', '\\underset{ $0 }{ ${VISUAL} }', 'mA' },
  { 'C', '\\cancel{ ${VISUAL} }', 'mA' },
  { 'K', '\\cancelto{ $0 }{ ${VISUAL} }', 'mA' },
  { 'S', '\\sqrt{ ${VISUAL} }', 'mA' },

  -- Physics, quantum, chemistry
  { 'kbt', 'k_{B}T', 'mA' }, { 'msun', 'M_{\\odot}', 'mA' }, { 'dag', '^{\\dagger}', 'mA' },
  { 'o+', '\\oplus ', 'mA' }, { 'oxx', '\\otimes ', 'mA' }, { 'box', '\\boxed{$0}$1 ', 'mA' },
  { 'bra', '\\bra{$0} $1', 'mA' }, { 'ket', '\\ket{$0} $1', 'mA' }, { 'brk', '\\braket{ $0 | $1 } $2', 'mA' },
  { 'outer', '\\ket{${0:\\psi}} \\bra{${0:\\psi}} $1', 'mA' },
  { 'pu', '\\pu{ $0 }', 'mA' }, { 'cee', '\\ce{ $0 }', 'mA' },
  { 'he4', '{}^{4}_{2}He ', 'mA' }, { 'he3', '{}^{3}_{2}He ', 'mA' }, { 'iso', '{}^{${0:4}}_{${1:2}}${2:He}', 'mA' },

  -- Environments
  { 'pmat', '\\left(\\begin{array}{}\n$0\n\\end{array}\\right)', 'mA' },
  { 'bmat', '\\left[\\begin{array}{}\n$0\n\\end{array}\\right]', 'mA' },
  { 'Bmat', '\\left\\{\\begin{array}{}\n$0\n\\end{array}\\right\\}', 'mA' },
  { 'vmat', '\\left|\\begin{array}{}\n$0\n\\end{array}\\right|', 'mA' },
  { 'Vmat', '\\left\\|\\begin{array}{}\n$0\n\\end{array}\\right\\|', 'mA' },
  { 'matrix', '\\begin{array}{}\n$0\n\\end{array}', 'mA' },
  { 'cases', '\\begin{cases}\n$0\n\\end{cases}', 'mA' },
  { 'align', '\\begin{align}\n$0\n\\end{align}', 'mA' },
  { 'array', '\\begin{array}\n$0\n\\end{array}', 'mA' },

  -- Brackets (plain (), [] and {} are handled by nvim-autopairs)
  { 'avg', '\\langle $0 \\rangle $1', 'mA' },
  { 'norm', '\\lvert $0 \\rvert $1', 'mA', priority = 1 },
  { 'Norm', '\\lVert $0 \\rVert $1', 'mA', priority = 1 },
  { 'ceil', '\\lceil $0 \\rceil $1', 'mA' },
  { 'floor', '\\lfloor $0 \\rfloor $1', 'mA' },
  { 'lr(', '\\left( $0 \\right) $1', 'mA' },
  { 'lr{', '\\left\\{ $0 \\right\\} $1', 'mA' },
  { 'lr[', '\\left[ $0 \\right] $1', 'mA' },
  { 'lr|', '\\left| $0 \\right| $1', 'mA' },
  { 'lra', '\\left< $0 \\right> $1', 'mA' },
}

local snippets, autosnippets = build(plain)

-- Pattern-based snippets -----------------------------------------------------

local function split(words)
  return vim.split(words, ' ', { trimempty = true })
end

local greek = split 'alpha beta gamma Gamma delta Delta epsilon varepsilon zeta eta theta vartheta Theta iota kappa lambda Lambda mu nu xi omicron pi rho varrho sigma Sigma tau upsilon Upsilon phi varphi Phi chi psi Psi omega Omega'
local symbols = split 'parallel perp partial nabla hbar ell infty oplus ominus otimes oslash square star dagger vee wedge subseteq subset supseteq supset emptyset exists nexists forall implies impliedby iff setminus neg lor land bigcup bigcap cdot times simeq approx'
local relations = split 'leq geq neq gg ll equiv sim propto rightarrow leftarrow Rightarrow Leftarrow leftrightarrow to mapsto cap cup in sum prod exp ln log det dots vdots ddots pm mp int iint iiint oint'
local trig = split 'arcsin sin arccos cos arctan tan csc sec cot'
local hyperbolic = split 'sinh cosh tanh coth'
-- Commands that begin like a shorter one above; never split these apart
local longer = split 'inf injlim intercal top pmod pmb leqslant geqslant sumlimits cupdot logical expandafter'

local add = build.pattern(autosnippets)

-- alpha -> \alpha, sin -> \sin ... (only when something comes before it)
for _, list in ipairs { greek, symbols, trig, split 'exp log ln det int' } do
  for _, word in ipairs(list) do
    add(word, { priority = word == 'int' and 900 or 950 + #word, needs_before = true }, function()
      return '\\' .. word
    end)
  end
end

-- \alphax -> \alpha x
local known = vim.iter({ greek, symbols, relations, trig, hyperbolic, longer }):flatten():totable()
local spaced = {}
for _, list in ipairs { greek, symbols, relations, trig, hyperbolic } do
  for _, word in ipairs(list) do
    spaced[word] = true
  end
end
add('\\(%a+)', {
  priority = 800,
  when = function(cmd)
    local head, last = cmd:sub(1, -2), cmd:sub(-1)
    if not spaced[head] or (vim.tbl_contains(trig, head) and last == 'h') then
      return false
    end
    return not vim.iter(known):any(function(word)
      return vim.startswith(word, cmd)
    end)
  end,
}, function(cmd)
  return '\\' .. cmd:sub(1, -2) .. ' ' .. cmd:sub(-1)
end)

-- "\alpha sr" -> \alpha^{2}, "\alpha hat" -> \hat{\alpha}
local greek_or_symbol = {}
for _, word in ipairs(vim.list_extend(vim.list_slice(greek), symbols)) do
  greek_or_symbol[word] = true
end
local postfix = {
  sr = '\\%s^{2}',
  cb = '\\%s^{3}',
  hat = '\\hat{\\%s}',
  dot = '\\dot{\\%s}',
  bar = '\\bar{\\%s}',
  vec = '\\vec{\\%s}',
  tilde = '\\tilde{\\%s}',
  und = '\\underline{\\%s}',
}
for suffix, format in pairs(postfix) do
  add('\\(%a+) ' .. suffix, {
    priority = 1100,
    when = function(cmd)
      return greek_or_symbol[cmd]
    end,
  }, function(cmd)
    return format:format(cmd)
  end)
end

-- xhat -> \hat{x}, x,. -> \mathbf{x}
local accents = { hat = 'hat', bar = 'bar', dot = 'dot', ddot = 'ddot', tilde = 'tilde', und = 'underline', vec = 'vec' }
accents[',%.'], accents['%.,'] = 'mathbf', 'mathbf'
for suffix, command in pairs(accents) do
  local priority = suffix == 'dot' and 900 or suffix == 'ddot' and 1100 or 1000
  add('(%a)' .. suffix, { priority = priority + #suffix + 1 }, function(letter)
    return ('\\%s{%s}'):format(command, letter)
  end)
end
for _, suffix in ipairs { ',%.', '%.,' } do
  add('\\(%a+)' .. suffix, {
    priority = 1100,
    when = function(cmd)
      return greek_or_symbol[cmd]
    end,
  }, function(cmd)
    return ('\\boldsymbol{\\%s}'):format(cmd)
  end)
end

-- x2 -> x_{2}, \hat{x}2 -> \hat{x}_{2}
add('(%a)(%d)', { priority = 900 }, function(letter, digit)
  return ('%s_{%s}'):format(letter, digit)
end)
for _, command in ipairs { 'hat', 'vec', 'mathbf' } do
  add('\\' .. command .. '{(%a)}(%d)', { priority = 1100 }, function(letter, digit)
    return ('\\%s{%s}_{%s}'):format(command, letter, digit)
  end)
end

-- iden3 -> 3x3 identity matrix
add('iden(%d)', { priority = 1000 }, function(size)
  local lines = { '\\begin{pmatrix}' }
  local n = tonumber(size)
  for row = 1, n do
    local cells = {}
    for col = 1, n do
      cells[col] = row == col and '1' or '0'
    end
    table.insert(lines, table.concat(cells, ' & ') .. (row < n and ' \\\\' or ''))
  end
  table.insert(lines, '\\end{pmatrix}')
  return lines
end)

-- paxy + Tab -> partial derivative
build.pattern(snippets)('pa(%a)(%a)', { priority = 900 }, function(top, bottom)
  return ('\\frac{ \\partial %s }{ \\partial %s } '):format(top, bottom)
end)

return snippets, autosnippets
