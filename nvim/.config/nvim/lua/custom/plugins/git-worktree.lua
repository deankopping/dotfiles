return {
  {
    'polarmutex/git-worktree.nvim',
    version = '^2',
    dependencies = { 'nvim-lua/plenary.nvim', 'nvim-telescope/telescope.nvim' },
    config = function()
      local Hooks = require 'git-worktree.hooks'
      local config = require 'git-worktree.config'

      -- No hooks are registered by default
      Hooks.register(Hooks.type.SWITCH, Hooks.builtins.update_current_buffer_on_switch)
      Hooks.register(Hooks.type.DELETE, function()
        vim.cmd(config.update_on_change_command)
      end)

      local telescope = require 'telescope'
      telescope.load_extension 'git_worktree'

      -- In the list picker: <CR> switches, <M-d> deletes, <C-f> toggles forced deletion
      vim.keymap.set('n', '<leader>gw', telescope.extensions.git_worktree.git_worktree, { desc = '[G]it [W]orktrees' })

      -- The plugin's create picker first moves into the git dir, which only works in a bare repo,
      -- so ask for the branch and folder instead. An unknown branch is created from HEAD.
      local function create_worktree()
        vim.ui.input({ prompt = 'Branch: ' }, function(branch)
          if not branch or branch == '' then
            return
          end
          local root = vim.fn.systemlist({ 'git', 'rev-parse', '--show-toplevel' })[1]
          local default = vim.fn.fnamemodify(root, ':h') .. '/' .. vim.fn.fnamemodify(root, ':t') .. '-' .. branch:gsub('/', '-')
          vim.ui.input({ prompt = 'Folder: ', default = default, completion = 'dir' }, function(path)
            if not path or path == '' then
              return
            end
            require('git-worktree').create_worktree(vim.fn.fnamemodify(path, ':p'), branch)
          end)
        end)
      end
      vim.keymap.set('n', '<leader>gW', create_worktree, { desc = '[G]it create [W]orktree' })
    end,
  },
}
