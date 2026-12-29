--------------------------------------------------------------------------------
-- Options
--------------------------------------------------------------------------------
vim.o.winborder = "single"
vim.o.undofile = true
vim.o.wrap = false
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.scrolloff = 3
vim.o.synmaxcol = 500
vim.o.maxmempattern = 20000
vim.o.hlsearch = false
vim.o.follow = true
vim.o.mouse = "a"
vim.o.fillchars = "eob: ,diff: "
vim.o.diffopt = vim.o.diffopt .. ",algorithm:histogram"
vim.o.guicursor = "n-v-c-ci:block,i-ve:ver25,r-cr-o:hor20,t:block-TermCursor"
vim.o.cedit = "<C-x>"

vim.o.number = true
vim.o.relativenumber = true
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.cursorlineopt = "number"

vim.o.pumheight = 10
vim.o.pumborder = vim.o.winborder
vim.o.completeopt = "menuone,noselect,fuzzy"
vim.o.wildmode = "longest:full"
vim.o.shortmess = vim.o.shortmess .. "c"

vim.o.tabstop = 4
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.softtabstop = 4

vim.o.langmap = [[йq,цw,уe,кr,еt,нy,гu,шi,щo,зp,х[,ъ],]]
    .. [[фa,ыs,вd,аf,пg,рh,оj,лk,дl,ж\;,э',]]
    .. [[яz,чx,сc,мv,иb,тn,ьm,б\,,ю.,]]
    .. [[ЁQ,ЦW,УE,КR,ЕT,НY,ГU,ШI,ЩO,ЗP,Х{,Ъ},]]
    .. [[ФA,ЫS,ВD,АF,ПG,РH,ОJ,ЛK,ДL,Ж\:,Э",]]
    .. [[ЯZ,ЧX,СC,МV,ИB,ТN,ЬM,Б<,Ю>]]

vim.g.clipboard = "osc52"
vim.g.netrw_banner = 0
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.diagnostic.config({ virtual_text = true })

--------------------------------------------------------------------------------
-- Theme
--------------------------------------------------------------------------------
function _G.Tabline()
    local s = ""

    for i = 1, vim.fn.tabpagenr("$") do
        local is_current = (i == vim.fn.tabpagenr())
        local win = vim.fn.tabpagewinnr(i)
        local buf = vim.fn.tabpagebuflist(i)[win]
        local name = vim.api.nvim_buf_get_name(buf):gsub("/+$", "")
        local close = vim.bo[buf].modified and " + " or " × "
        name = name == "" and "[No Name]" or vim.fn.fnamemodify(name, ":t")

        s = s .. " " .. (is_current and "%#TabLineSel#" or "%#TabLine#")
        s = s .. "%" .. i .. "T"
        s = s .. name .. "%" .. i .. "X" .. close
        s = s .. "%" .. i .. "T"
    end

    return s .. "%#TabLineFill#%T"
end

function _G.Statusline()
    local s = " %<%f %m%r%="
    local progress = vim.ui.progress_status()
    local diagnostic = vim.diagnostic.status()

    if #progress > 0 then
        s = s .. " " .. progress
    end

    if #diagnostic > 0 then
        s = s .. " " .. diagnostic
    end

    return s .. " %l:%c %p%% "
end

vim.cmd("colorscheme jungle")
vim.o.ruler = false
vim.o.tabline = "%!v:lua.Tabline()"
vim.o.statusline = "%!v:lua.Statusline()"

local collapsed = "+"
local expanded = "-"

--------------------------------------------------------------------------------
-- Plugins
--------------------------------------------------------------------------------
vim.pack.add({
    "https://github.com/nvim-mini/mini.icons",
    "https://github.com/neovim/nvim-lspconfig",
    "https://github.com/ibhagwan/fzf-lua",
    "https://github.com/dlyongemallo/diffview-plus.nvim",
    "https://github.com/NeogitOrg/neogit",
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/MeanderingProgrammer/render-markdown.nvim",
    "https://github.com/mfussenegger/nvim-dap",
    "https://github.com/igorlfs/nvim-dap-view",
}, {
    confirm = false,
    load = true,
})

vim.cmd("packadd nvim.difftool")
vim.cmd("packadd nvim.undotree")

local icons = require("mini.icons")
local treesitter = require("nvim-treesitter")
local render = require("render-markdown")
local fzf = require("fzf-lua")
local diffview = require("diffview")
local neogit = require("neogit")
local dap = require("dap")
local dapview = require("dap-view")

local images = require("dangooddd.images")
local utils = require("dangooddd.utils")
local floaterm = require("dangooddd.terminal.floaterm")
local ipython = require("dangooddd.terminal.ipython")
local opencode = require("dangooddd.terminal.opencode")

images.setup()
icons.setup()
treesitter.setup()

render.setup({
    preset = "obsidian",
    change_events = { "BufWinEnter", "BufFilePost" },
    sign = { enabled = false },
    code = { border = "thick" },
    pipe_table = { border_virtual = true, grid = true },
    custom_handlers = {
        markdown_inline = {
            extends = true,
            parse = images.markdown
        },
        latex = {
            parse = images.latex
        },
    },
})

fzf.setup({
    winopts = {
        backdrop = 100,
        title_flags = false,
        border = vim.o.winborder,
        preview = {
            horizontal = "right:50%",
            layout = "horizontal",
            border = vim.o.winborder,
        },
    },
})

diffview.setup({
    signs = { fold_closed = collapsed, fold_open = expanded },
    view = {
        default = { layout = "diff1_inline" },
        file_history = { layout = "diff1_inline" },
        inline = { deletion_highlight = "full_width" },
    },
})

neogit.setup({
    commit_editor = { spell_check = false },
    disable_context_highlighting = true,
    highlight = vim.g.neogit_highlight,
    integrations = { diffview = true, fzf_lua = true },
    signs = {
        hunk = { collapsed, expanded },
        item = { collapsed, expanded },
        section = { collapsed, expanded },
    },
})

dapview.setup({
    auto_toggle = true,
    follow_tab = true,
    winbar = { controls = { enabled = true } },
    windows = { position = "below", size = 0.3 },
    icons = { collapsed = collapsed .. " ", expanded = expanded .. " " },
})

dap.adapters = {
    debugpy = {
        type = "executable",
        command = "python3",
        args = { "-m", "debugpy.adapter" },
    },
}

dap.configurations = {
    python = {
        {
            type = "debugpy",
            request = "launch",
            name = "Launch file",
            program = "${file}",
        },
    },
}

--------------------------------------------------------------------------------
-- Keybinds / Commands
--------------------------------------------------------------------------------
vim.api.nvim_create_user_command("Venv", function(opts)
    utils.venv(opts.fargs[1])
end, { nargs = 1, complete = "dir" })

vim.api.nvim_create_user_command("Update", function()
    treesitter.update()
    vim.pack.update()
end, {})

vim.keymap.set({ "n", "x" }, "<leader>y", '"+y')
vim.keymap.set({ "n", "x" }, "<leader>p", '"+p')
vim.keymap.set({ "n", "x" }, "<leader>P", '"+P')
vim.keymap.set({ "i", "c" }, "<C-b>", "<Left>")
vim.keymap.set({ "i", "c" }, "<C-f>", "<Right>")

vim.keymap.set("n", "-", "<Plug>(nvim-dir-up)")
vim.keymap.set("n", "<C-w>x", "<Cmd>tabclose<CR>")
vim.keymap.set("n", "<leader>q", "<Cmd>copen<CR>")
vim.keymap.set("n", "<leader>c", "<Cmd>cclose<CR>")
vim.keymap.set("n", "<leader>r", vim.lsp.buf.format)

for i = 1, 5 do
    vim.keymap.set("n", "<C-w>" .. i, "<Cmd>tabnext " .. i .. "<CR>")
end

vim.keymap.set("n", "<leader>e", function()
    vim.diagnostic.setqflist({ open = true })
end)

vim.keymap.set("n", "<leader>tw", function()
    vim.o.wrap = not vim.o.wrap
end)

vim.keymap.set("n", "<leader>th", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end)

vim.keymap.set("n", "<leader>ff", fzf.files)
vim.keymap.set("n", "<leader>fh", fzf.helptags)
vim.keymap.set("n", "<leader>fb", fzf.buffers)
vim.keymap.set("n", "<leader>fg", fzf.git_files)
vim.keymap.set("n", "<leader>fd", fzf.diagnostics_workspace)
vim.keymap.set("n", "<leader>fl", fzf.live_grep)
vim.keymap.set("n", "<leader>fz", fzf.builtin)
vim.keymap.set("n", "<leader>fr", fzf.resume)

vim.keymap.set("n", "<leader>gg", neogit.open)
vim.keymap.set("n", "<leader>gd", diffview.toggle)

vim.keymap.set("n", "<leader>dc", dap.continue)
vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint)
vim.keymap.set("n", "<leader>do", dapview.toggle)

vim.keymap.set({ "n", "t" }, [[<C-/>]], floaterm.toggle)

vim.keymap.set("n", "<leader>jo", ipython.toggle)
vim.keymap.set("n", "<leader>jc", ipython.close)
vim.keymap.set("v", "<leader>jv", ipython.send)
vim.keymap.set("n", "<leader>js", ipython.install)
vim.keymap.set({ "n", "t" }, "<C-j>", ipython.focus)

vim.keymap.set("n", "<leader>ko", opencode.toggle)
vim.keymap.set("n", "<leader>kc", opencode.close)
vim.keymap.set({ "n", "t" }, "<C-k>", opencode.focus)

vim.keymap.set({ "n", "v" }, "<leader>kk", function()
    opencode.send()
    opencode.focus()
end)

--------------------------------------------------------------------------------
-- Hooks
--------------------------------------------------------------------------------
vim.api.nvim_create_autocmd("UIEnter", {
    once = true,
    callback = function()
        require("vim._core.ui2").enable()
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "directory",
    callback = function(event)
        vim.wo[0][0].signcolumn = "no"

        local function action(fcmd, dcmd)
            local name = vim.fn.getline(".")
            local path = vim.fn.shellescape(name, true)
            local cmd  = vim.endswith(name, "/") and dcmd or fcmd
            return ":!" .. cmd .. " " .. path
        end

        vim.keymap.set("n", "t", ":!touch ", { buf = event.buf })
        vim.keymap.set("n", "m", ":!mkdir -p ", { buf = event.buf })

        vim.keymap.set("n", "r", function()
            return action("mv") .. " "
        end, { buf = event.buf, expr = true })

        vim.keymap.set("n", "c", function()
            return action("cp", "cp -r") .. " "
        end, { buf = event.buf, expr = true })

        vim.keymap.set("n", "d", function()
            return action("rm", "rm -rf")
        end, { buf = event.buf, expr = true })
    end,
})

vim.api.nvim_create_autocmd("User", {
    pattern = "DirReadPost",
    callback = function(event)
        local buf = event.buf
        local ns = vim.api.nvim_create_namespace("DirIcons")
        local names = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

        if names[1] == "" then
            return
        end

        for i, name in ipairs(names) do
            local kind = vim.endswith(name, "/") and "directory" or "file"
            local icon, hl = icons.get(kind, name)

            vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, {
                virt_text = { { icon .. " ", hl } },
                virt_text_pos = "inline",
            })
        end
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    callback = vim.schedule_wrap(function(event)
        local lang = vim.treesitter.language.get_lang(event.match)
        local buf = event.buf

        if not lang or not require("nvim-treesitter.parsers")[lang] then
            return
        end

        local start = function()
            if pcall(vim.treesitter.start, buf, lang) then
                if vim.treesitter.query.get(lang, "indents") then
                    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
                return true
            end
        end

        if not start() then
            treesitter.install(lang):await(function(err, done)
                if not err and done and vim.api.nvim_buf_is_valid(buf) then
                    start()
                end
            end)
        end
    end),
})

local chars = {}
for i = 32, 126 do
    chars[#chars + 1] = string.char(i)
end

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(event)
        local client = assert(vim.lsp.get_client_by_id(event.data.client_id))

        if client:supports_method("textDocument/completion") then
            local provider = client.server_capabilities.completionProvider or {}
            provider.triggerCharacters = chars
            client.server_capabilities.completionProvider = provider

            vim.lsp.completion.enable(true, client.id, event.buf, {
                autotrigger = true,
                convert = function()
                    return { menu = "" }
                end,
            })
        end
    end,
})

--------------------------------------------------------------------------------
-- LSP
--------------------------------------------------------------------------------
vim.lsp.config("ruff", {
    on_init = function(client)
        client.server_capabilities.hoverProvider = false
    end,
})

vim.lsp.config("lua_ls", {
    settings = {
        Lua = {
            runtime = { version = "LuaJIT" },
            workspace = {
                library = {
                    vim.env.VIMRUNTIME,
                    vim.fs.joinpath(vim.fn.stdpath("data"), "site", "pack", "core", "opt"),
                },
            },
            diagnostics = {
                disable = {
                    "missing-fields",
                    "missing-return",
                    "duplicate-set-field",
                },
            },
        },
    },
})

vim.lsp.config("texlab", {
    settings = {
        texlab = {
            build = {
                executable = "latexmk",
                args = {
                    "-lualatex",
                    "-interaction=nonstopmode",
                    "-outdir=build",
                    "%f",
                },
                onSave = true,
            },
        },
    },
})

vim.lsp.config("bashls", {
    filetypes = { "sh", "zsh" },
    settings = {
        bashIde = {
            shellcheckArguments = {
                "--exclude=SC1090,SC1091,SC2076,SC2164",
            },
        },
    },
})

vim.lsp.enable("ruff")
vim.lsp.enable("ty")
vim.lsp.enable("clangd")
vim.lsp.enable("texlab")
vim.lsp.enable("bashls")
vim.lsp.enable("jsonls")
vim.lsp.enable("lua_ls")
vim.lsp.enable("ts_ls")
