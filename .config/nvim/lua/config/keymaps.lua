-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Like <leader>gf, but includes commits from all branches (and tags/remotes) via `git log --all`.
-- <c-g> toggles live mode: typing then runs `git log --all -S <text>` on this file.
-- Uses its own finder because Snacks' git_log_file appends -S (and cmd_args, in its rename
-- detection) after `-- <file>`, which makes git fail with "--follow requires exactly one pathspec".
-- Finder ctx whose search is empty, so Snacks doesn't append its own `-S <text>` (we add it ourselves)
local function without_search(ctx)
  return setmetatable({ filter = setmetatable({ search = "" }, { __index = ctx.filter }) }, { __index = ctx })
end

local function file_log_all_branches(opts, ctx)
  local file = vim.api.nvim_buf_get_name(ctx.filter.current_buf)
  local dir = vim.fn.fnamemodify(file, ":h")
  local root = Snacks.git.get_root(dir) or dir
  local search = ctx.filter.search

  -- Old names of the file, so the preview still shows its diff in commits before a rename
  local files = { file }
  local res = vim.system({ "git", "log", "--all", "--follow", "--name-only", "--format=", "--", file }, { cwd = root, text = true }):wait()
  if res.code == 0 then
    local seen = { [file] = true }
    for _, name in ipairs(vim.split(res.stdout, "\n", { trimempty = true })) do
      local abs = root .. "/" .. name
      if not seen[abs] then
        seen[abs] = true
        files[#files + 1] = abs
      end
    end
  end

  local cmd_args = { "--all", "--follow" }
  if search ~= "" then
    -- joined form: a separate "-S" "--" (mid-typing "--apparent") makes git treat "--" as end of options
    cmd_args[#cmd_args + 1] = "-S" .. search
  end
  vim.list_extend(cmd_args, { "--", file })

  local log_opts = vim.tbl_extend("force", opts, { current_file = false, follow = false, cwd = root, cmd_args = cmd_args })
  -- hide the search from the Snacks finder so it doesn't append its own -S after the pathspec
  local find = require("snacks.picker.source.git").log(log_opts, without_search(ctx))
  return function(cb)
    find(function(item)
      item.file = file
      item.files = files
      cb(item)
    end)
  end
end

vim.keymap.set("n", "<leader>gF", function()
  Snacks.picker.git_log_file({
    finder = file_log_all_branches,
    supports_live = true,
    title = "Git File History (all branches)",
  })
end, { desc = "Git Current File History (All Branches)" })

-- Search content history across all branches: typing runs `git log --all -S <text>`
-- (commits that added/removed <text>; the preview shows the diff)
vim.keymap.set("n", "<leader>gx", function()
  Snacks.picker.git_log({
    live = true,
    title = "Git Pickaxe (all branches)",
    finder = function(opts, ctx)
      local cmd_args = { "--all" }
      if ctx.filter.search ~= "" then
        cmd_args[#cmd_args + 1] = "-S" .. ctx.filter.search -- joined form, see file_log_all_branches
      end
      local log_opts = vim.tbl_extend("force", opts, { cmd_args = cmd_args })
      return require("snacks.picker.source.git").log(log_opts, without_search(ctx))
    end,
  })
end, { desc = "Git Search Content History (All Branches)" })

-- H/L jump to the first non-blank character / end of line, instead of LazyVim's
-- default of switching to the previous/next buffer ([b and ]b still do that)
vim.keymap.set({ "n", "x", "o" }, "H", "_", { desc = "First Non-Blank Character" })
vim.keymap.set({ "n", "x", "o" }, "L", "$", { desc = "End of Line" })
vim.keymap.set("n", "<c-p>", function() Snacks.picker.git_files() end, { desc = "File picker" })
