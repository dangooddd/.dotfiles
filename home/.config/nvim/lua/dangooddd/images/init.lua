---@class images.Request
---@field node TSNode
---@field kind "image"|"inline"|"display"
---@field key string
---@field render fun(dir: string)

local M = {}
local Context = require("render-markdown.request.context")
local Marks = require("render-markdown.lib.marks")
local Node = require("render-markdown.lib.node")

local latex = require("dangooddd.images.latex")
local markdown = require("dangooddd.images.markdown")
local placeholders = require("dangooddd.images.placeholders")
local render = require("render-markdown")

local limit = vim.async.semaphore(8)
local cache_size = 256
local cache = {}
local views = {}

---@param data string
---@param offset integer
---@return integer
local function u32be(data, offset)
    local a, b, c, d = data:byte(offset, offset + 3)
    return ((a * 256 + b) * 256 + c) * 256 + d
end

local function refresh(entry)
    for buf, view in pairs(views) do
        if (not entry or view.used[entry])
            and vim.api.nvim_buf_is_loaded(buf)
            and render.get(buf)
            and vim.fn.bufwinid(buf) ~= -1
        then
            render.render({ buf = buf })
        end
    end
end

---@return boolean
local function is_used(item)
    for _, view in pairs(views) do
        if view.used[item] then
            return true
        end
    end

    return false
end

---@param generate fun(dir: string)
local function render_image(entry, generate)
    local dir
    entry.started = true

    vim.async.run(limit.with, limit, function()
        if not is_used(entry) then
            entry.started = false
            return
        end

        dir = vim.fn.tempname()
        vim.fn.mkdir(dir, "p")
        generate(dir)
        return vim.fn.readblob(dir .. "/preview.png")
    end):on_complete(vim.schedule_wrap(function(err, png)
        if dir then
            vim.fn.delete(dir, "rf")
        end

        if not err and png and #png >= 24 then
            entry.png = png
            entry.width = u32be(png, 17)
            entry.height = u32be(png, 21)
            refresh(entry)
        end
    end))
end

local function trim_cache()
    for i = #cache, 1, -1 do
        local entry = cache[i]
        local placements = entry.placements
        local remove = #cache > cache_size and not is_used(entry)

        if remove then
            table.remove(cache, i)
        end

        for j = #placements, 1, -1 do
            local placement = placements[j]
            if remove or (#placements > 1 and not is_used(placement)) then
                placeholders.del(placement.id)
                table.remove(placements, j)
            end
        end
    end
end

---@param buf integer
local function get_view(buf)
    local context = Context.get(buf)
    local view = views[buf]
    if view and view.context == context then
        return view
    end

    local width, height = math.huge, math.huge
    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        if vim.api.nvim_win_get_config(win).relative == "" then
            local offset = vim.fn.getwininfo(win)[1].textoff
            width = math.min(width, vim.api.nvim_win_get_width(win) - offset)
            height = math.min(height, vim.api.nvim_win_get_height(win))
        end
    end

    view = { context = context, width = width, height = height, used = {} }
    views[buf] = view
    vim.schedule(trim_cache)

    return view
end

---@param request images.Request
local function get_image(view, request)
    local entry
    for i, image in ipairs(cache) do
        if image.key == request.key then
            entry = table.remove(cache, i)
            break
        end
    end

    entry = entry or { key = request.key, placements = {} }
    view.used[entry] = true
    table.insert(cache, 1, entry)

    if not entry.started then
        render_image(entry, request.render)
    end

    return entry.png and entry
end

---@param cols integer
---@param rows integer
---@return render.md.mark.Line[]
local function place(view, image, cols, rows)
    local available
    for _, placement in ipairs(image.placements) do
        if placement.cols == cols and placement.rows == rows then
            view.used[placement] = true
            return placement.lines
        end

        if not is_used(placement) then
            available = placement
        end
    end

    if not available then
        available = { id = placeholders.upload(image.png) }
        table.insert(image.placements, available)
    end

    available.cols, available.rows = cols, rows
    available.lines = placeholders.render(available.id, cols, rows)
    view.used[available] = true

    return available.lines
end

---@param kind "image"|"inline"|"display"
---@param indent integer
---@return integer?, integer?
local function size(view, image, kind, indent)
    local max_width = math.min(view.width - indent, placeholders.limit)
    local max_height = math.min(math.floor(view.height / 2), placeholders.limit)

    if max_width < 1 or max_height < 1 or view.width == math.huge then
        return
    end

    local cell = placeholders.cell
    local cols, rows
    if kind == "image" then
        cols = image.width / cell.width
        rows = image.height / cell.height
    else
        cols, rows = latex.size(image, kind, cell)
        if not cols or not rows or (kind == "inline" and cols > max_width) then
            return
        end
    end

    local fit = math.min(1, max_width / cols, max_height / rows)
    local width = math.min(max_width, math.max(1, math.ceil(cols * fit)))
    local height = math.min(max_height, math.max(1, math.ceil(rows * fit)))

    return width, height
end

---@param request images.Request
---@param marks render.md.Marks
local function draw(view, request, marks)
    local image = get_image(view, request)
    if not image then
        return
    end

    local buf = view.context.buf
    local config = view.context.config
    local node = Node.new(buf, request.node)
    local kind = request.kind
    local line = vim.api.nvim_buf_get_lines(buf, node.start_row, node.start_row + 1, false)[1]
    local indent = vim.fn.strdisplaywidth(line:sub(1, node.start_col):match("^%s*"))
    local width, height = size(view, image, kind, indent)

    if not width or not height then
        return
    end

    local lines = place(view, image, width, height)
    if kind == "inline" then
        marks:over(config.latex, true, node, {
            conceal = "",
            virt_text = lines[1],
            virt_text_pos = "inline",
        })
        return
    end

    if kind == "display" then
        if node.end_row > node.start_row and node.end_col == 0 then
            node.end_row = node.end_row - 1
            node.end_col = #vim.api.nvim_buf_get_lines(buf, node.end_row, node.end_row + 1, false)[1]
        end

        indent = indent + math.floor((view.width - indent - width) / 2)
    end

    local margin = string.rep(" ", indent)
    local padded = {}
    for i, line in ipairs(lines) do
        padded[i] = { { margin }, line[1] }
    end

    if kind == "display" then
        marks:replace(config.latex, node, padded)
    else
        marks:over(config.link, false, node, { virt_lines = padded })
    end
end

---@param buf integer
---@param requests images.Request[]
---@return render.md.Mark[]
local function parse(buf, requests)
    local view = get_view(buf)
    local marks = Marks.new(view.context, true)

    for _, request in ipairs(requests) do
        draw(view, request, marks)
    end

    return marks:get()
end

---@param ctx render.md.handler.Context
---@return render.md.Mark[]
function M.markdown(ctx)
    return parse(ctx.buf, markdown.parse(ctx))
end

---@param ctx render.md.handler.Context
---@return render.md.Mark[]
function M.latex(ctx)
    return parse(ctx.buf, latex.parse(ctx))
end

function M.setup()
    placeholders.setup(refresh)
    local group = vim.api.nvim_create_augroup("Images", { clear = true })

    vim.api.nvim_create_autocmd("BufHidden", {
        group = group,
        callback = function(o)
            if views[o.buf] then
                views[o.buf] = nil
                trim_cache()
            end
        end,
    })

    vim.api.nvim_create_autocmd({ "ColorScheme", "VimResume" }, {
        group = group,
        callback = function()
            refresh()
        end,
    })
end

return M
