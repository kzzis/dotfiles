---@type LazySpec
return {
  -- Local development checkout of differ.nvim
  dir = vim.fn.expand "~/Dev/ai-review.nvim",
  name = "differ.nvim",
  -- チェックアウトが無い環境ではスキップ（lazy のエラーを避ける）
  cond = function() return vim.uv.fs_stat(vim.fn.expand "~/Dev/ai-review.nvim") ~= nil end,
  cmd = {
    "Differ",
    "DifferAsk",
    "DifferClose",
    "DifferRefresh",
    "DifferToggleChat",
    "DifferToggleFiles",
    "DifferExplain",
    "DifferExplainToggle",
    "DifferExplainClear",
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
