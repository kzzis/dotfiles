-- 実行: SNACKS_GHOSTTY=1 TERM_PROGRAM=ghostty nvim --headless -u ~/.config/nvim/init.lua -S ~/.config/nvim/tests/snacks_image_mermaid.lua
-- mermaid ブロックが自動で inline 画像（virt_lines）になることを確認する。mmdc が必要（初回は変換に数秒）
local function run()
  local f = vim.fn.tempname() .. ".md"
  vim.fn.writefile({ "```mermaid", "graph TD", "A-->B", "```" }, f)
  vim.cmd("edit " .. f)
  assert(
    vim.wait(8000, function() return vim.b.snacks_image_attached == true end, 100),
    "snacks image が自動アタッチされていない（AstroNvim が image.doc.enabled=false にしていないか）"
  )
  assert(
    vim.wait(30000, function()
      local ns = vim.api.nvim_get_namespaces()["snacks.image"] -- 最初の配置まで存在しない
      if not ns then return false end
      for _, m in ipairs(vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, { details = true })) do
        if m[4].virt_lines then return true end
      end
    end, 200),
    "mermaid の画像が virt_lines として配置されていない（mmdc / identify 代替を確認）"
  )
end

local ok, err = pcall(run)
io.stdout:write((ok and "OK: mermaid inline image placed" or ("FAIL: " .. tostring(err))) .. "\n")
vim.cmd(ok and "qa!" or "cquit 1")
