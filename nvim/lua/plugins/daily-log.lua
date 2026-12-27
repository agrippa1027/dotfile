return {
  {
    dir = vim.fn.expand("~/dev/daily-log.nvim"),
    main = "daily-log",
    cmd = {
      "Log", "Today", "Agenda", "LogTodo", "LogPlan",
      "LogProjects", "LogProjectAdd",
      "ProjectLog", "ProjectToday", "ProjectAgenda", "ProjectTodo", "ProjectPlan",
    },
    opts = { dir = "~/Log" },
  },
}
