local palette = require("palette")
require("nvim-treesitter").install({ "swift" }):wait(300000)

vim.api.nvim_set_hl(0, "@lsp.type.identifier", { fg = palette.bright.cyan })

vim.lsp.enable("sourcekit")
