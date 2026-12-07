-- Local development checkout of differ.nvim (https://github.com/kzzis/differ.nvim)
-- ~/Dev/differ.nvim を優先し、旧名の ~/Dev/ai-review.nvim にも対応する。
local dir
for _, path in ipairs { "~/Dev/differ.nvim", "~/Dev/ai-review.nvim" } do
  local expanded = vim.fn.expand(path)
  if vim.uv.fs_stat(expanded) then
    dir = expanded
    break
  end
end

---@type LazySpec
return {
  dir = dir or vim.fn.expand "~/Dev/differ.nvim",
  name = "differ.nvim",
  -- チェックアウトが無い環境ではスキップ（lazy のエラーを避ける）
  cond = dir ~= nil,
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
