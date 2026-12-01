-- Capture list of recently opened buffers

local recent_file = "/tmp/recent"
local recent_bufs = {}
local recent_index = {}

local function vim_enter_cb()
  if vim.uv.fs_stat(recent_file) then
    -- load the 50 most recent files opened
    local files = vim.fn.readfile(recent_file, "", -50)
    local rb = {}

    for _, v in ipairs(files) do
      if not recent_index[v] then
        table.insert(rb, 1, v)
        recent_index[v] = true
      end
    end

    vim.list_extend(recent_bufs, rb)
  end
end

local function vim_leave_pre_cb()
  vim.fn.writefile(recent_bufs, recent_file)
end

local function buf_add_cb(ev)
  if ev.match == "" then
    return
  end

  table.insert(recent_bufs, 1, ev.match)
  recent_index[ev.match] = true
end

local function preview_item(file)
  return vim.fn.readfile(file)
end

local function recent()
  local cwd = vim.fn.getcwd()
  local files = vim.tbl_map(function(v)
    if string.find(v, cwd) == 1 then
      local f, _ = string.gsub(v, cwd .. "/", "", 1)
      return f
    else
      return v
    end
  end, recent_bufs)

  if MiniPick then
  else
    vim.ui.select(files, { kind = "file", prompt = "Recent files", preview_item = preview_item }, function(f)
      if not f then
        return
      end
      -- make sure file still exists
      if not vim.uv.fs_fstat(f) then
        return
      end

      local bufnr = vim.fn.bufadd(f)
      vim.fn.bufload(bufnr)
      vim.bo[bufnr].buflisted = true
      vim.api.nvim_set_current_buf(bufnr)
    end)
  end
end

local M = {
  setup = function()
    vim.api.nvim_create_autocmd("VimEnter", { callback = vim_enter_cb })
    vim.api.nvim_create_autocmd("BufAdd", { callback = buf_add_cb })
    vim.api.nvim_create_autocmd("VimLeavePre", { callback = vim_leave_pre_cb })
  end,
  recent = recent,
}

return M
