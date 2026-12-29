-- The Mac shortcuts run the plugin inside their own terminal.
local api, uv = vim.api, vim.uv
local socket = vim.env.LOG_SOCKET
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

vim.opt.termguicolors = true
vim.opt.mouse = "a"
vim.opt.shortmess:append("I")
vim.opt.showmode = false
vim.opt.ruler = false
-- Keep the statusline at the bottom edge until a prompt is opened.
vim.opt.laststatus = 2
vim.opt.cmdheight = 0
vim.opt.showcmd = false
vim.opt.fillchars = { eob = " " }
vim.opt.modeline = false
vim.opt.autoread = false
vim.opt.timeoutlen = 300
vim.opt.ttimeoutlen = 20
vim.opt.scrolloff = 3

-- Resolve only our own Ghostty parent, including the macOS login wrapper.
local function parent_terminal()
  local pid = uv.os_getppid()
  for _ = 1, 5 do
    local info = vim
      .system({ "/bin/ps", "-p", tostring(pid), "-o", "ppid=,comm=" }, { text = true })
      :wait()
    local parent, name = info.stdout:match("^%s*(%d+)%s+([^\n]+)")
    if not parent then
      return
    end
    if name:match("/Ghostty%.app/Contents/MacOS/ghostty$") then
      return pid
    end
    pid = tonumber(parent)
  end
end

local function cancel_expiry()
  if expire then
    expire:stop()
    expire:close()
    expire = nil
  end
end

local function dismiss()
  if not terminal or not vim.env.LOG_HIDE or vim.fn.executable(vim.env.LOG_HIDE) ~= 1 then
    vim.cmd("qa")
    return
  end
  local result = vim.system({ vim.env.LOG_HIDE, tostring(terminal) }):wait(1000)
  if result.code ~= 0 then
    vim.cmd("qa")
    return
  end
  api.nvim_set_current_buf(api.nvim_create_buf(false, true))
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
  -- Finish the previous insert session before entering the new draft.
  vim.cmd.stopinsert()
  cancel_expiry()
  vim.defer_fn(function()
    log.open(mode, day)
  end, 10)
  return terminal or 0
end

api.nvim_create_autocmd("VimLeavePre", {
  once = true,
  callback = function()
    if terminal and vim.env.LOG_HIDE and vim.fn.executable(vim.env.LOG_HIDE) == 1 then
      vim.fn.jobstart({ vim.env.LOG_HIDE, tostring(terminal), "finish" }, { detach = true })
    end
  end,
})

api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    if socket then
      terminal = parent_terminal()
      uv.fs_rmdir(socket .. ".opening")
    end
    if not log.open(vim.env.LOG_MODE or "capture", vim.env.LOG_DAY or "today") then
      vim.keymap.set("n", "q", function()
        vim.cmd("qa")
      end, { buffer = true })
    end
  end,
})
