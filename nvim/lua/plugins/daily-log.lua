return {
  {
    dir = vim.fn.expand("~/dev/daily-log.nvim"),
    main = "daily-log",
    cmd = { "Log", "Today", "Agenda", "LogTodo", "LogPlan" },
    opts = { dir = "~/Log" },
  },
}
