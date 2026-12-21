-- Options are automatically loaded before lazy.nvim startup.
require("config.remote_clipboard").setup()

vim.opt.relativenumber = true

vim.g.autoformat = false
vim.opt.conceallevel = 0

vim.g.lazyvim_php_lsp = "intelephense"
