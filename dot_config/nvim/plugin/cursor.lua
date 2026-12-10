function ChangeCursorColor()
  local insp = vim.inspect_pos()

  local tokens = {}
  for _, v in ipairs(insp.extmarks) do
    table.insert(tokens, v.opts)
  end
  for _, v in ipairs(insp.semantic_tokens) do
    table.insert(tokens, v.opts)
  end
  for i, v in ipairs(insp.treesitter) do
    v.index = i
    if v.priority == nil then
      v.priority = vim.hl.priorities.treesitter
    end
    table.insert(tokens, v)
  end
  for i, v in ipairs(insp.syntax) do
    v.index = i
    -- NOTE: if we find this clobbers some extmarks that it shouldn't, set to -1
    v.priority = vim.hl.priorities.syntax
    table.insert(tokens, v)
  end

  table.sort(tokens, function(a, b)
    if a.priority == b.priority and a.index and b.index then
      return a.index > b.index
    end
    return a.priority > b.priority
  end)

  local hi = {}
  for _, t in ipairs(tokens) do
    hi = vim.api.nvim_get_hl(0, { create = false, name = t.hl_group_link })
    -- vim.print(hi)
    if hi.fg ~= nil then
      vim.api.nvim_set_hl(0, "Cursor", { bg = hi.fg, fg = hi.bg })
      break
    end
  end
  if hi.fg == nil then
    vim.api.nvim_set_hl(0, "Cursor", {})
  end
end

vim.api.nvim_create_autocmd({ "CursorMoved", "LspTokenUpdate", "TextChanged", "BufEnter", "WinEnter", "ColorScheme" }, {
  callback = ChangeCursorColor,
})
