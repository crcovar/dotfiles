vim.o.number = true
vim.o.relativenumber = true
vim.o.numberwidth = 5

vim.o.cursorline = true
vim.o.shiftwidth = 2
vim.o.expandtab = true
vim.o.colorcolumn = "50,72,80"
vim.o.termguicolors = true
vim.o.guicursor = "n-v-c-sm:block-Cursor/lCursor,i-ci-ve:ver25,r-cr-o:hor20,t:block-blinkon500-blinkoff500-TermCursor"

vim.o.clipboard = "unnamedplus"
vim.o.wrap = false

-- Completion
-- vim.o.complete = ".,w,b,u,o"
vim.o.completeopt = "fuzzy,menuone,noinsert,popup"
vim.o.autocomplete = true

-- Setup folding
vim.o.foldmethod = "expr"
vim.o.foldcolumn = "auto"
vim.o.foldtext = ""
vim.o.statuscolumn = "%l %C"
-- Keep folds from collapsing while we work
local folds_group = vim.api.nvim_create_augroup("folds", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)

    -- LSP folding if available
    if client ~= nil and client:supports_method("textDocument/foldingRange") and vim.wo.foldexpr == 0 then
      local win = vim.api.nvim_get_current_win()
      vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
    end
    -- LSP completion
    vim.lsp.completion.enable(true, ev.data.client_id, ev.buf, {
      autotrigger = true,
      convert = function(item)
        return { abbr = item.label:gsub("%b()", "") }
      end,
    })
  end,
})
vim.api.nvim_create_autocmd("InsertEnter", {
  group = folds_group,
  pattern = "*",
  callback = function()
    vim.o.foldmethod = "manual"
  end,
})
vim.api.nvim_create_autocmd("InsertLeave", {
  group = folds_group,
  pattern = "*",
  callback = function()
    local mode = vim.fn.mode(1)
    if mode == "n" then
      vim.o.foldmethod = "expr"
    end
  end,
})

vim.o.exrc = true

-- Undercurls
vim.cmd([[let &t_Cs = "\e[4:3m"]])
vim.cmd([[let &t_Ce = "\e[4:0m"]])

vim.o.spell = true

-- Highlight selection on yank
vim.api.nvim_create_autocmd("TextYankPost", {
  pattern = "*",
  callback = function()
    vim.highlight.on_yank({ higroup = "Visual", timeout = 500 })
  end,
})

-- enable our generic language server, use for format on save
vim.lsp.enable("efm")

-- LSP Format on save
vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function()
    vim.lsp.buf.format({ silent = true })
  end,
})

vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, { noremap = true, silent = true })

-- snippets keymapping
vim.keymap.set("n", "<C-j>", vim.snippet.expand, { silent = true })

-- Use abbreviations to expand snippets.
function vim.snippet.add(trigger, body, opts)
  vim.keymap.set("ia", trigger, function()
    local c = vim.fn.nr2char(vim.fn.getchar(0))
    if c ~= "" then
      vim.api.nvim_feedkeys(trigger .. c, "i", true)
      return
    end
    -- change the folding to manual before snippet expansion to avoid
    -- creating a fold in insert mode over our snippets
    vim.o.foldexpr = "manual"
    vim.snippet.expand(body)
    vim.o.foldexpr = "expr"
  end, opts)
end

vim.o.confirm = true

vim.cmd.colorscheme("covar")

require("vim._core.ui2").enable({})

-- Caddyfile
vim.filetype.add({
  extension = {
    caddy = "caddy",
  },
  filename = {
    Caddyfile = "caddy",
    ["Caddyfile.dev"] = "caddy",
  },
})

-- PLAYGROUND. Everything Below this line is just for messing around

-- AppleScript filetype
vim.filetype.add({
  extension = {
    applescript = "applescript",
  },
})

function fd(cmdarg, cmdcomplete)
  local args = { "fd", "--type", "f", "--color=never" }
  if cmdarg then
    table.insert(args, cmdarg)
  end
  return vim.fn.systemlist(args)
end

vim.g.editorconfig = false
