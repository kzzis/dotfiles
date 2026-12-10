---@type LazySpec
return {
  -- Local development checkout of differ.nvim
  dir = vim.fn.expand "~/Dev/differ.nvim",
  name = "differ.nvim",
  -- チェックアウトが無い環境ではスキップ（lazy のエラーを避ける）
  cond = function() return vim.uv.fs_stat(vim.fn.expand "~/Dev/differ.nvim") ~= nil end,
  cmd = {
    "Differ",
    "DifferAsk",
    "DifferClose",
    "DifferRefresh",
    "DifferToggleChat",
    "DifferToggleFiles",
    "DifferFilesView",
    "DifferExplain",
    "DifferExplainToggle",
    "DifferExplainClear",
    "DifferComment",
    "DifferComments",
    "DifferCommentsClear",
    "DifferSubmit",
    "DifferEdit",
    "DifferTerminalLog",
    "DifferNextHunk",
    "DifferPrevHunk",
    "DifferCancel",
    "DifferReset",
    "DifferTerminal",
    "DifferBack",
  },
  opts = {},
  keys = {
    { "<leader>df", "<cmd>Differ<cr>", desc = "Differ" },
    { "<leader>dl", "<cmd>DifferToggleFiles<cr>", desc = "Differ: toggle file list" },
    { "<leader>dc", "<cmd>DifferToggleChat<cr>", desc = "Differ: toggle chat" },
  },
}
