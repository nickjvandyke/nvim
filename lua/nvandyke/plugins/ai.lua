return {
  {
    'nickjvandyke/opencode.nvim',
    dir = '~/dev/opencode.nvim',
    config = function()
      ---@type opencode.Opts
      vim.g.opencode_opts = {
        reload = {
          enabled = true,
        },
      }

      vim.keymap.set({ 'n' }, 'goo', function()
        return require('opencode').operator() .. '_'
      end, { desc = 'Mention line to OpenCode', expr = true })
      vim.keymap.set('n', 'goo', function()
        return require('opencode').operator() .. '_'
      end, { expr = true, desc = 'Mention line to opencode' })
    end,
  },
}
