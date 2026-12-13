local M = {}
local utils = require("dangooddd.utils")

local dpi = 576
local scale = 0.8
local display = {
    align = true,
    alignat = true,
    flalign = true,
    gather = true,
    multline = true,
    equation = true,
    displaymath = true,
}

local preamble = [[
\usepackage[active,tightpage]{preview}
\renewcommand{\PreviewBorder}{0.15pt}
\DeclareMathSizes{10}{10}{7}{6}
\renewcommand{\frac}[2]{\vcenter{\hbox{$\genfrac{}{}{}{2}{#1}{#2}$}}}
]]

local template = [[
\documentclass{article}
\pagestyle{empty}
\usepackage[T2A]{fontenc}
\usepackage[utf8]{inputenc}
\usepackage[english,russian]{babel}
\usepackage{amsmath,amssymb,xcolor}
%s
\definecolor{fg}{HTML}{%s}
\begin{document}\color{fg}
%s
\end{document}
]]

---@param kind "inline"|"display"
---@return number?, number?
function M.size(image, kind, cell)
    local cols = image.width / cell.width
    local rows = image.height / cell.height

    if kind == "inline" then
        if image.height > dpi * 16 / 72 then
            return
        end

        local cells = cols / rows
        return math.max(math.floor(cells + 0.5), math.ceil(cells * 0.92)), 1
    end

    local fit = scale * cell.height * 72 / (dpi * 10)
    return cols * fit, rows * fit
end

---@param dir string
---@param document string
local function render(dir, document)
    local opts = {
        cwd = dir,
        text = true,
        timeout = 10000,
        env = { openin_any = "p", openout_any = "p" },
    }

    vim.fn.writefile(vim.split(document, "\n", { plain = true }), dir .. "/formula.tex")

    utils.run({
        "latex",
        "-interaction=nonstopmode",
        "-halt-on-error",
        "-no-shell-escape",
        "formula.tex",
    }, opts)

    utils.run({
        "dvipng",
        "-q",
        "--nogs",
        "-T", "tight",
        "-D", tostring(dpi),
        "-bg", "Transparent",
        "-o", "preview.png",
        "formula.dvi",
    }, opts)
end

---@param ctx render.md.handler.Context
---@return images.Request[]
function M.parse(ctx)
    local formula = vim.trim(vim.treesitter.get_node_text(ctx.root, ctx.buf))
    if formula == "" then
        return {}
    end

    local start_row, start_col, end_row, end_col = ctx.root:range()
    local node = ctx.root:named_child(0)
    local inline = node and node:type() == "inline_formula" and end_col ~= 0

    if not inline and end_col ~= 0 then
        local first = vim.api.nvim_buf_get_lines(ctx.buf, start_row, start_row + 1, false)[1]
        local last = vim.api.nvim_buf_get_lines(ctx.buf, end_row, end_row + 1, false)[1]

        if first:sub(1, start_col):find("%S") or last:sub(end_col + 1):find("%S") then
            inline = true
        end
    end

    if inline then
        if start_row ~= end_row then
            return {}
        end

        formula = formula:gsub("^%$%$(.-)%$%$$", "$%1$")
        formula = string.format([[\begin{preview}\color{fg}\rule[-2.8pt]{0pt}{12pt}%s\end{preview}]], formula)
    else
        if ctx.root:named_child_count() == 1 then
            formula = vim.trim(formula:match("^%$%$(.-)%$%$$") or formula)
        end

        local env = formula:match("^\\begin%s*{([%a]+)%*?}")
        if not display[env] and not formula:find("%$") and not formula:match("^\\%[") then
            formula = "$\\displaystyle " .. formula .. "$"
        end
    end

    local hl = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
    local fg = string.format("%06X", hl.fg or 0xffffff)
    local kind = inline and "inline" or "display"

    local request = {
        node = ctx.root,
        kind = kind,
        key = "formula:" .. fg .. ":" .. kind .. ":" .. formula,
        render = function(dir)
            render(dir, string.format(template, inline and preamble or "", fg, formula))
        end,
    }

    return { request }
end

return M
