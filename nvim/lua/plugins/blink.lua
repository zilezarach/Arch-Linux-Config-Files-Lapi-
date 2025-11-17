require("blink.cmp").setup({
  sources = {
    default = {
      "lsp",
      "path",
      "buffer", -- your normal sources
      -- remove or comment out dadbod
      -- 'vim-dadbod-completion',
    },
  },
})
