return {
  {
    'neovim/nvim-lspconfig',
    config = function()
      -- Extend lspconfig defaults
      -- Atm it doesn't support merging with lsp/<server>.lua

      -- https://writewithharper.com/docs/integrations/neovim
      vim.lsp.config('harper_ls', {
        filetypes = { 'markdown' },
        settings = {
          ['harper-ls'] = {
            linters = {
              -- SentenceCapitalization = false,
              SpellCheck = false,
            },
          },
        },
      })

      vim.lsp.config('emmylua_ls', {
        settings = {
          Lua = {
            runtime = {
              version = 'LuaJIT',
              requirePattern = {
                'lua/?.lua',
                'lua/?/init.lua',
              },
            },
            workspace = {
              library = {
                '$VIMRUNTIME',
                '$LLS_Addons/luvit',
                '$HOME/.local/share/nvim/lazy',
              },
              ignoreGlobs = { '**/*_spec.lua' },
            },
          },
        },
      })

      vim.lsp.enable {
        'lua_ls',
        -- 'emmylua_ls',
        'graphql',
        'terraformls',
        'intelephense',
        'basedpyright',
        'yamlls',
        'circleci',
        -- 'harper_ls',
        'tsgo',
        'eslint',
        'cssls',
        'vue_ls',
      }

      vim.keymap.set('n', 'grn', function()
        vim.lsp.buf.rename()
      end, { desc = 'LSP Rename' })

      -- Manual completion trigger. Accept with <C-y>.
      vim.keymap.set('i', '<C-space>', function()
        vim.lsp.completion.get()
      end, { desc = 'LSP completion' })

      -- Register native LSP completion side effects (snippet expansion, text edits).
      -- 'autocomplete' pulls candidates through 'omnifunc'; autotrigger stays off.
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('nvandyke-lsp-completion', { clear = true }),
        callback = function(ev)
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          if client and client:supports_method('textDocument/completion') then
            vim.lsp.completion.enable(true, client.id, ev.buf)
          end
        end,
      })

      -- Depends on the theme, apparently
      -- vim.api.nvim_set_hl(0, 'VirtualTextError', { link = 'DiagnosticVirtualLinesError' })
      -- vim.api.nvim_set_hl(0, 'VirtualTextWarn', { link = 'DiagnosticVirtualLinesWarn' })
      -- vim.api.nvim_set_hl(0, 'VirtualTextInfo', { link = 'DiagnosticVirtualLinesInfo' })
      -- vim.api.nvim_set_hl(0, 'VirtualTextHint', { link = 'DiagnosticVirtualLinesHint' })

      vim.lsp.codelens.enable(false)

      vim.diagnostic.config {
        signs = {
          priority = 200,
          text = {
            [vim.diagnostic.severity.ERROR] = '',
            [vim.diagnostic.severity.WARN] = '',
            [vim.diagnostic.severity.INFO] = '',
            [vim.diagnostic.severity.HINT] = '󰠠',
          },
          -- linehl = {
          --   [vim.diagnostic.severity.ERROR] = 'Error',
          --   [vim.diagnostic.severity.WARN] = 'Warn',
          --   [vim.diagnostic.severity.INFO] = 'Info',
          --   [vim.diagnostic.severity.HINT] = 'Hint',
          -- },
        },
        -- virtual_text = {
        --   -- current_line = true,
        --   prefix = '',
        -- },
        virtual_lines = {
          current_line = true,
        },
        severity_sort = true,
        underline = true,
        float = {
          source = true,
        },
        jump = {
          -- severity = { min = vim.diagnostic.severity.WARN },
        },
      }
    end,
  },
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    dependencies = {
      'Bilal2453/luvit-meta',
    },
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        -- { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
        { path = 'snacks.nvim', words = { 'Snacks' } },
        { path = 'lazy.nvim', words = { 'LazyVim' } },
      },
    },
  },
  {
    'rachartier/tiny-code-action.nvim',
    event = 'LspAttach',
    dependencies = {
      { 'nvim-lua/plenary.nvim' },
      { 'folke/snacks.nvim' },
    },
    opts = {
      backend = 'delta',
      picker = 'snacks',
    },
  },
}
