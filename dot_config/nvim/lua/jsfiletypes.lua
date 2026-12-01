MiniDeps.add("dmmulroy/ts-error-translator.nvim")

require("ts-error-translator").setup()
require("nvim-treesitter").install({ "ecma", "typescript" }):wait(300000)

vim.treesitter.start()
vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

vim.lsp.enable({ "tailwindcss", "ts_ls" })
