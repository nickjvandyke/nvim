-- Native autocompletion (Neovim 0.13+)
-- 'o' pulls LSP candidates from 'omnifunc', which vim.lsp sets automatically.
vim.opt.autocomplete = true
vim.opt.autocompletedelay = 100
vim.opt.completeopt = 'menu,menuone,popup,fuzzy,noselect'
vim.opt.complete = '.,w,b,u,o'

-- Highlight completion items without inserting them. Accept with <C-y>.
vim.keymap.set('i', '<C-n>', function()
  return vim.fn.pumvisible() == 1 and '<Down>' or '<C-n>'
end, { expr = true, desc = 'Select next completion item' })
vim.keymap.set('i', '<C-p>', function()
  return vim.fn.pumvisible() == 1 and '<Up>' or '<C-p>'
end, { expr = true, desc = 'Select previous completion item' })

-- Manual LSP completion trigger.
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

-- Do not autocomplete in floating windows (e.g. snacks picker input).
vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
  group = vim.api.nvim_create_augroup('nvandyke-autocomplete-float', { clear = true }),
  callback = function()
    local is_float = vim.api.nvim_win_get_config(0).relative ~= ''
    vim.bo.autocomplete = not is_float
  end,
})

-- Command-line popup for : commands
vim.opt.wildmode = 'noselect:lastused,full'
vim.opt.wildoptions = 'pum'
vim.api.nvim_create_autocmd('CmdlineChanged', {
  pattern = ':',
  callback = function()
    vim.fn.wildtrigger()
  end,
})
