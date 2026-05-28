return {
  'ray-x/go.nvim',
  dependencies = {
    'ray-x/guihua.lua',
    'neovim/nvim-lspconfig',
    'mfussenegger/nvim-dap',
    'rcarriga/nvim-dap-ui',
    'leoluz/nvim-dap-go',
  },
  ft = { 'go', 'gomod' },
  config = function()
    require('go').setup {
      lsp_cfg = {
        settings = {
          gopls = {
            gofumpt = false, -- standard gofmt (less aggressive than gofumpt)
          },
        },
      },
      lsp_gofumpt = false,
      lsp_document_formatting = true,
      -- go.nvim uses vim.lsp.codelens.enable(), removed in Neovim 0.11
      lsp_codelens = false,
      -- Kickstart's LspAttach autocmd provides navigation keymaps
      lsp_keymaps = false,
      golangci_lint = {
        default = 'standard',
        severity = vim.diagnostic.severity.WARN,
      },
      dap_debug = true,
      dap_debug_keymap = false,
    }

    -- Match Python-style 4-space indent visually (Go still formats with tabs)
    vim.api.nvim_create_autocmd('FileType', {
      pattern = 'go',
      callback = function()
        vim.opt_local.tabstop = 4
        vim.opt_local.shiftwidth = 4
        vim.opt_local.softtabstop = 4
        vim.opt_local.expandtab = false
      end,
    })

    local format_grp = vim.api.nvim_create_augroup('GoFormat', { clear = true })
    vim.api.nvim_create_autocmd('BufWritePre', {
      pattern = '*.go',
      group = format_grp,
      callback = function()
        vim.lsp.buf.format { async = false, timeout_ms = 2000 }
      end,
    })

    -- Neovim 0.11+ codelens API (go.nvim's built-in handler is incompatible)
    local codelens_grp = vim.api.nvim_create_augroup('GoCodeLens', { clear = true })
    local function refresh_codelens(bufnr)
      bufnr = bufnr or vim.api.nvim_get_current_buf()
      if vim.bo[bufnr].filetype ~= 'go' then
        return
      end
      for _, client in ipairs(vim.lsp.get_clients { bufnr = bufnr }) do
        if client.name == 'gopls' and client:supports_method('textDocument/codeLens', bufnr) then
          vim.lsp.codelens.refresh { bufnr = bufnr }
          return
        end
      end
    end
    vim.api.nvim_create_autocmd('LspAttach', {
      group = codelens_grp,
      callback = function(args)
        vim.defer_fn(function()
          refresh_codelens(args.buf)
        end, 100)
      end,
    })
    vim.api.nvim_create_autocmd({ 'BufEnter', 'InsertLeave' }, {
      pattern = '*.go',
      group = codelens_grp,
      callback = function()
        refresh_codelens()
      end,
    })
  end,
  build = ':lua require("go.install").update_all_sync()',
}
