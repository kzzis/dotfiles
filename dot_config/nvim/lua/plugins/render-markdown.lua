---@type LazySpec
return {
  "MeanderingProgrammer/render-markdown.nvim",
  ft = { "markdown" },
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  opts = {
    -- mermaid は snacks.image が図に置き換える。装飾すると閉じ行の conceal と干渉して図が切れる
    code = { disable = { "mermaid" } },
    -- 既定だとカーソル行で conceal が全モード解除される。ノーマルでは隠したままにして、insert でソースを出す
    win_options = { concealcursor = { rendered = "nc" } },
  },
}
