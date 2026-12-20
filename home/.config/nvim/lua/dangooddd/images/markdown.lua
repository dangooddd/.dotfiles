local M = {}
local utils = require("dangooddd.utils")

---@param node TSNode
---@param buf integer
---@return images.Request?
local function resolve(node, buf)
    local source
    for child in node:iter_children() do
        if child:type() == "link_destination" then
            source = vim.treesitter.get_node_text(child, buf)
            source = (source:match("^<(.*)>$") or source):gsub("\\(%p)", "%1")
            break
        end
    end

    if not source or source:match("^%a[%w+.-]*:") then
        return
    end

    local name = vim.api.nvim_buf_get_name(buf)
    local cwd = name ~= "" and vim.fs.dirname(name) or vim.fn.getcwd()
    source = vim.fs.normalize(vim.fs.abspath(vim.uri.decode(source), { cwd = cwd }))

    local stat = vim.uv.fs_stat(source)
    if not stat or stat.type ~= "file" then
        return
    end

    return {
        node = node,
        kind = "image",
        key = string.format("image:%s:%s:%s:%s", source, stat.size, stat.mtime.sec, stat.mtime.nsec),
        render = function(dir)
            utils.run({ "magick", source .. "[0]", "-auto-orient", "-strip", "PNG32:preview.png" }, {
                cwd = dir,
                text = true,
                timeout = 10000,
            })
        end,
    }
end

---@param ctx render.md.handler.Context
---@return images.Request[]
function M.parse(ctx)
    local requests = {}
    local query = vim.treesitter.query.parse("markdown_inline", "(image) @image")

    for _, node in query:iter_captures(ctx.root, ctx.buf) do
        local request = resolve(node, ctx.buf)
        if request then
            requests[#requests + 1] = request
        end
    end

    return requests
end

return M
