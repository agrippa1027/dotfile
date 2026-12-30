-- The Mac shortcuts run the plugin inside their own terminal.
local api, uv = vim.api, vim.uv
local socket = vim.env.LOG_SOCKET
local helper = vim.env.LOG_HIDE
local expire, terminal

-- The popup skips LazyVim. Load just its theme, with the same transparency.
local theme = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "hubbamax.nvim")
if uv.fs_stat(vim.fs.joinpath(theme, "colors", "hubbamax.lua")) then
  vim.opt.runtimepath:prepend(theme)
  require("hubbamax.config").setup({ transparent_background = true })
  vim.cmd.colorscheme("hubbamax")
end

vim.opt.runtimepath:prepend(vim.fn.expand("~/dev/daily-log.nvim"))
local log = require("daily-log")

vim.o.termguicolors = true
vim.o.mouse = "a"
vim.opt.shortmess:append("I")
vim.o.showmode = false
vim.o.ruler = false
vim.o.laststatus = 2
vim.o.cmdheight = 0
vim.o.showcmd = false
vim.o.fillchars = "eob: "
vim.o.modeline = false
vim.o.autoread = false
vim.o.timeoutlen = 300
vim.o.ttimeoutlen = 20
vim.o.scrolloff = 3

-- Follow only our own parent chain. The note can open before ps returns.
local function find_terminal(pid, depth)
  if pid <= 1 or depth > 5 then
    return
  end
  local cmd = { "/bin/ps", "-p", tostring(pid), "-o", "ppid=,comm=" }
  local function on_parent(info)
    local parent, name = (info.stdout or ""):match("^%s*(%d+)%s+([^\n]+)")
    if name and name:match("/Ghostty%.app/Contents/MacOS/ghostty$") then
      terminal = pid
    elseif parent then
      find_terminal(tonumber(parent), depth + 1)
    end
  end
  -- Without process access, dismiss falls back to quitting the editor.
  pcall(vim.system, cmd, { text = true }, vim.schedule_wrap(on_parent))
end

local function cancel_expiry()
  if expire then
    expire:stop()
    expire:close()
    expire = nil
  end
end

local function dismiss()
  if not terminal or vim.fn.executable(helper) ~= 1 then
    vim.cmd("qa")
    return
  end
  local result = vim.system({ helper, tostring(terminal) }):wait(1000)
  if result.code ~= 0 then
    vim.cmd("qa")
    return
  end
  api.nvim_set_current_buf(api.nvim_create_buf(false, true))
  vim.bo.bufhidden = "wipe"
  vim.wo.statusline = " Daily Log"
  cancel_expiry()
  expire = vim.defer_fn(function()
    vim.cmd("qa")
  end, 5 * 60 * 1000)
end

log.setup({
  dir = vim.env.LOG_DIR or "~/Log",
  standalone = true,
  close_key = "⌘W", -- log.sh sends F12 for this shortcut
  on_close = dismiss,
})

function _G.daily_log_open(mode, day)
  cancel_expiry()
  local open = vim.schedule_wrap(function()
    log.open(mode, day)
  end)
  -- Starting a new draft before InsertLeave can drop it back into normal mode.
  if vim.fn.mode():match("^[iR]") then
    api.nvim_create_autocmd("InsertLeave", { once = true, callback = open })
    vim.cmd.stopinsert()
  else
    open()
  end
  return terminal or 0
end

api.nvim_create_autocmd("VimLeavePre", {
  once = true,
  callback = function()
    if terminal and vim.fn.executable(helper) == 1 then
      vim.fn.jobstart({ helper, tostring(terminal), "finish" }, { detach = true })
    end
  end,
})

api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    if not log.open(vim.env.LOG_MODE or "capture", vim.env.LOG_DAY or "today") then
      vim.keymap.set("n", "q", function()
        vim.cmd("qa")
      end, { buffer = true })
    end
    if socket then
      uv.fs_rmdir(socket .. ".opening")
      if helper and vim.fn.executable(helper) == 1 then
        find_terminal(uv.os_getppid(), 1)
      end
    end
  end,
})
