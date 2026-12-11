require("nvim-treesitter").install({ "commonlisp" }):wait(300000)
vim.treesitter.start()
vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

vim.api.nvim_create_user_command("NvlimeCleanScrollbars", function()
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    local name = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w))
    if name == "nvlime://scrollbar" then
      pcall(vim.api.nvim_win_close, w, true)
    end
  end
end, {})

vim.keymap.set("i", "<C-Space>", "<C-X><C-O>")
