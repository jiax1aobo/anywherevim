-- =====================
-- # Basic Options
-- =====================

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.cursorline = true
vim.opt.hlsearch = false
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
-- vim.opt.winborder = 'rounded'  与 smear-cursor 冲突
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'nvim_treesitter#foldexpr()'
vim.opt.foldlevel = 99
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.g.mapleader = " "

-- =====================
-- # LSP Options
-- =====================

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("setup-lsp", { clear = true }),
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if client then
			if client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
				vim.keymap.set("n", "<leader>th", function()
					vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
				end, { buffer = event.buf, desc = "LSP: toggle inlay hint" })
			end
		end

		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = event.buf, desc = "LSP: goto definition" })
		vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = event.buf, desc = "LSP: goto declaration" })
		vim.diagnostic.config({
			virtual_text = true,
			virtual_line = false,
			float = { source = true },
		})
	end,
})

vim.lsp.config("*", { root_markers = { ".git", ".gitignore", ".vscode", ".idea" } })

-- ### LUA

vim.lsp.enable("lua_ls")
vim.lsp.config("lua_ls", {
	filetypes = { "lua" },
	cmd = { "lua-language-server" },
})

-- ### C/C++

vim.lsp.enable("clangd")
vim.lsp.config("clangd", {
	filetypes = { "c", "cpp" },
	cmd = { "clangd", "--clang-tidy" },
	root_markers = {
		".clangd",
		".clangd-tidy",
		".clangd-format",
		"compile_commands.json",
		"compile_flags.txt",
		"configure.ac",
		"CMakeLists.txt",
		"cmake-build-debug",
		"cmake-build-release",
	},
})
vim.lsp.enable("cmake")
vim.lsp.config("cmake", {
	filetypes = { "cmake" },
	cmd = { "cmake-language-server" },
	root_markers = {
		"CMakePresets.json", "CTestConfig.cmake", "build",
		"cmake-build-debug",
		"cmake-build-release",
		"cmake",
	},
	init_options = { buildDirectory = { "build", "cmake-build-debug", "cmake-build-release" } },
})

-- =====================
-- # Plugins Options
-- =====================

local gh_ = function(x)
	return "https://github.com/" .. x
end
local ghm = function(x)
	return "https://gitcode.com/gh_mirrors/" .. x
end
local ght = function(x)
	return "https://gitcode.com/GitHub_Trending/" .. x
end

-- ## DAP

vim.pack.add({
	{ src = ghm("nv/nvim-dap") },
	{ src = ghm("nv/nvim-dap-ui") },
	{ src = gh_("nvim-neotest/nvim-nio") }, -- needed by nvim-dap-ui
	{ src = ghm("nv/nvim-dap-view"), version = vim.version.range("1") },
	{ src = ghm("nv/nvim-dap-virtual-text") },
}, { load = false })
require("dapui").setup()
require("dap-view").setup()
require("nvim-dap-virtual-text").setup()
vim.keymap.set("n", "<leader>B", "<cmd>DapToggleBreakpoint<cr>", { desc = "DAP: toggle breakpoint" })
vim.keymap.set("n", "<leader>cb", "<cmd>DapClearBreakpoints<cr>", { desc = "DAP: clear breakpoints" })
vim.keymap.set("n", "<F7>", "<cmd>DapStepOut<cr>", { desc = "DAP: step out" })
vim.keymap.set("n", "<F8>", "<cmd>DapContinue<cr>", { desc = "DAP: continue debug" })
vim.keymap.set("n", "<F9>", "<cmd>DapStepOver<cr>", { desc = "DAP: step over" })
vim.keymap.set("n", "<F10>", "<cmd>DapStepInto<cr>", { desc = "DAP: step into" })
local dap = require("dap")
local dapui = require("dapui")
dap.listeners.before.attach.dapui_config = function()
	dapui.open()
end
dap.listeners.before.launch.dapui_config = function()
	dapui.open()
end
dap.listeners.before.event_terminated.dapui_config = function()
	dapui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
	dapui.close()
end
vim.fn.sign_define("DapBreakpoint", { text = "⭕️", texthl = "DapBreakpoint", linehl = "", numhl = "DapBreakpoint" })
vim.fn.sign_define("DapBreakpointCondition", { text = "⭕️",
	texthl = "DapBreakpointCondition",
	linehl = "DapBreakpointCondition",
	numhl = "DapBreakpointCondition",
})
vim.fn.sign_define("DapStopped", { text = "✅", texthl = "DapStopped", linehl = "DapStopped", numhl = "DapStopped" })
-- require('dap.ext.vscode').json_decode = require('json5').parse -- if need tailing comma, uncomment this
dap.adapters.codelldb = {
	type = "executable",
	command = "/Users/jiaxiaobo/.vscode/extensions/vadimcn.vscode-lldb-1.12.1/adapter/codelldb",
}

-- ## Colorscheme

vim.pack.add({ { src = ghm("nv/nvim"), name = "catppuccin" } })
vim.cmd("colorscheme catppuccin-nvim")
vim.cmd.hi("statusline guibg=none")
vim.cmd.hi("comment gui=none")

-- ## TreeSitter

vim.pack.add( { { src = ght("nv/nvim-treesitter") } })
require("nvim-treesitter").install({
	"cmake",
})
vim.api.nvim_create_autocmd('FileType', {
    pattern = {'lua', 'c', 'cpp', 'cmake', 'markdown', 'vim'},
    group = vim.api.nvim_create_augroup('tree-sitter-setup', {clear = true}),
    callback = function()
        vim.treesitter.start()
        vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end,
})

-- ## Complete

vim.pack.add({{src=ght('bl/blink.cmp'), version=vim.version.range('1.*')}})
require('blink.cmp').setup({
    fuzzy = { implementation = 'rust' }
})

-- ## File Explorer

vim.pack.add({{src=ghm('min/mini.files')}})
require('mini.files').setup({})
vim.keymap.set('n', '<leader>me', function() MiniFiles.open() end, {desc='MiniFiles: open'})
vim.keymap.set('n', '<leader>ms', function() MiniFiles.synchronize() end, {desc='MiniFiles: open'})

-- ## Status & Buffer & Tab

vim.pack.add({{src = ghm('nv/nvim-web-devicons')}})
require('nvim-web-devicons').setup()
vim.pack.add({{src= ght('lu/lualine.nvim')}})
require('lualine').setup()
vim.pack.add({{src= ghm('bu/bufferline.nvim')}})
vim.opt.termguicolors = true
require('bufferline').setup()

-- ## Cursor animate

vim.pack.add({{src=ghm('sme/smear-cursor.nvim')}})
require('smear_cursor').setup()

