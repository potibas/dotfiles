return {
  {
    "vim-test/vim-test",
    dependencies = { "preservim/vimux" },
    cmd = { "TestNearest", "TestFile", "TestSuite", "TestLast", "TestVisit" },
    keys = {
      { "<leader>tn", "<cmd>TestNearest<cr>", desc = "Test Nearest" },
      { "<leader>tf", "<cmd>TestFile<cr>", desc = "Test File" },
      { "<leader>ts", "<cmd>TestSuite<cr>", desc = "Test Suite" },
      { "<leader>tl", "<cmd>TestLast<cr>", desc = "Test Last" },
      { "<leader>tv", "<cmd>TestVisit<cr>", desc = "Test Visit" },
      { "<leader>tq", "<cmd>VimuxCloseRunner<cr>", desc = "Close Test Runner" },
    },
    init = function()
      vim.g["test#strategy"] = "vimux"
      vim.g.VimuxOrientation = "h"
      vim.g.VimuxHeight = "40%"
    end,
  },
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<leader>t", group = "test" },
      },
    },
  },
}
