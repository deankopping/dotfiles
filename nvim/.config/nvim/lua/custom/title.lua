-- Title the terminal tab with the git branch (or the folder outside a repo), so each
-- worktree's tab shows where it is. Refreshed on start, directory change and focus.
vim.o.title = true

local function update_title()
  local branch = vim.fn.systemlist({ 'git', 'branch', '--show-current' })[1]
  if vim.v.shell_error ~= 0 or not branch or branch == '' then
    branch = vim.fn.fnamemodify(vim.fn.getcwd(), ':t')
  end
  -- Ghostty can't colour a tab, so a green dot marks it as Neovim
  vim.o.titlestring = '🟢 ' .. branch
end

vim.api.nvim_create_autocmd({ 'VimEnter', 'DirChanged', 'FocusGained' }, {
  callback = update_title,
})
