-- mermaid ブロックのソース行を、insert モード以外では行ごと隠す。
-- snacks.image の conceal はカーソル位置・スクロールで切り替わるので使わず、こちらで固定する。
local M = {}
local ns = vim.api.nvim_create_namespace("mermaid_hide")
local query = vim.treesitter.query.parse(
  "markdown",
  '(fenced_code_block (info_string (language) @lang) (#eq? @lang "mermaid") (code_fence_content) @body) @block'
)

---@param buf number
---@param insert? boolean 省略時は現在のモードで判定
function M.refresh(buf, insert)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  if insert == nil then insert = vim.fn.mode():sub(1, 1) == "i" end
  if insert then return end
  local ok, parser = pcall(vim.treesitter.get_parser, buf, "markdown")
  if not ok or not parser then return end
  local root = parser:parse()[1]:root()
  local open_row ---@type number
  for id, node in query:iter_captures(root, buf) do
    local name = query.captures[id]
    if name == "block" then
      open_row = node:range()
    elseif name == "body" then
      -- 開き ``` から本文までを行ごと隠す。閉じ ``` は図の anchor なので行は残し、文字だけ隠す
      local _, _, er = node:range()
      vim.api.nvim_buf_set_extmark(buf, ns, open_row, 0, { end_row = er - 1, end_col = 0, conceal_lines = "" })
      local fence = vim.api.nvim_buf_get_lines(buf, er, er + 1, false)[1] or ""
      vim.api.nvim_buf_set_extmark(buf, ns, er, 0, { end_row = er, end_col = #fence, conceal = "" })
    end
  end
end

-- 図の最大サイズ（セル数）を拡大縮小して描き直す。
-- shortcut: 拡大はウィンドウの高さ・幅が上限（snacks 側の仕様）。それ以上は <Leader>mp のフロートか外部ビューア
function M.zoom(factor)
  local doc = Snacks.image.config.doc
  doc.max_width = math.max(10, math.floor(doc.max_width * factor))
  doc.max_height = math.max(5, math.floor(doc.max_height * factor))
  local buf = vim.api.nvim_get_current_buf()
  Snacks.image.placement.clean(buf)
  vim.api.nvim_exec_autocmds("BufWinEnter", { buffer = buf }) -- inline の update を起動して作り直させる
  vim.notify(("image max: %dx%d cells"):format(doc.max_width, doc.max_height))
end

function M.setup()
  vim.api.nvim_create_autocmd({ "FileType", "BufEnter", "TextChanged", "InsertLeave", "ModeChanged" }, {
    group = vim.api.nvim_create_augroup("mermaid_hide", { clear = true }),
    callback = function(ev)
      if vim.bo[ev.buf].filetype ~= "markdown" then return end
      -- ModeChanged は old:new 形式。insert に入る/出るときにここで反映する
      local insert = ev.event == "ModeChanged" and vim.v.event.new_mode:sub(1, 1) == "i" or nil
      vim.schedule(function() M.refresh(ev.buf, insert) end)
    end,
  })
end

return M
