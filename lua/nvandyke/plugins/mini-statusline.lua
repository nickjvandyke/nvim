local branch_cache = { cwd = nil, name = '' }

local function truncate(str, target_len)
  target_len = math.floor(target_len)
  if target_len > 0 and vim.fn.strchars(str) > target_len then
    return vim.fn.strcharpart(str, 0, target_len) .. '…'
  end
  return str
end

local function get_branch()
  local cwd = vim.fn.getcwd()
  if branch_cache.cwd == cwd then
    return branch_cache.name
  end

  local out = vim.fn.systemlist { 'git', 'branch', '--show-current' }
  local name = vim.v.shell_error == 0 and (out[1] or '') or ''
  if name == '' then
    local sha = vim.fn.systemlist { 'git', 'rev-parse', '--short', 'HEAD' }
    name = vim.v.shell_error == 0 and (sha[1] or '') or ''
  end

  branch_cache.cwd = cwd
  branch_cache.name = name
  return name
end

local function section_branch()
  local branch = get_branch()
  if branch == '' then
    return ''
  end
  branch = branch:gsub('%%', '%%%%')
  return ' ' .. truncate(branch, vim.o.columns / 7)
end

local function section_marks()
  local marks = {}
  local function add_marks(list)
    for _, mark in ipairs(list) do
      if mark.mark:match '%a' then
        table.insert(marks, mark.mark)
      end
    end
  end
  add_marks(vim.fn.getmarklist())
  add_marks(vim.fn.getmarklist(vim.api.nvim_get_current_buf()))
  return table.concat(marks, ' ')
end

local function section_grapple()
  local ok, grapple = pcall(require, 'grapple')
  if not ok then
    return ''
  end
  local ok_status, statusline = pcall(grapple.statusline, { include_icon = false })
  return ok_status and statusline or ''
end

local function section_filename()
  local name = vim.fn.expand '%:~:.'
  if name == '' then
    name = '[No Name]'
  end
  name = name:gsub('%%', '%%%%')

  local flags = ''
  if vim.bo.modified then
    flags = flags .. '[+]'
  end
  if not vim.bo.modifiable or vim.bo.readonly then
    flags = flags .. '[-]'
  end

  if flags ~= '' then
    return name .. ' ' .. flags
  end
  return name
end

local function section_filetype()
  local filetype = vim.bo.filetype
  if filetype == '' then
    return ''
  end

  local ok, devicons = pcall(require, 'nvim-web-devicons')
  if not ok then
    return ''
  end

  local icon = devicons.get_icon(vim.fn.expand '%:t')
  if icon == nil then
    icon = devicons.get_icon_by_filetype(filetype)
  end
  return icon or ''
end

local function section_diff()
  local summary = vim.b.minidiff_summary
  if summary == nil then
    return ''
  end

  local parts = {}
  if (summary.add or 0) > 0 then
    table.insert(parts, '%#MiniStatuslineDiffAdded# ' .. summary.add)
  end
  if (summary.change or 0) > 0 then
    table.insert(parts, '%#MiniStatuslineDiffChanged# ' .. summary.change)
  end
  if (summary.delete or 0) > 0 then
    table.insert(parts, '%#MiniStatuslineDiffRemoved# ' .. summary.delete)
  end
  return table.concat(parts, ' ')
end

local function section_search()
  local search = MiniStatusline.section_searchcount { trunc_width = 75 }
  if search == '' then
    return ''
  end
  return ' ' .. search
end

local function section_macro()
  local reg = vim.fn.reg_recording()
  if reg == '' then
    return ''
  end
  return '󰑋 ' .. reg
end

local function section_lsp()
  local clients = vim.lsp.get_clients { bufnr = 0 }
  local names = {}
  for _, client in ipairs(clients) do
    if not vim.tbl_contains(names, client.name) then
      table.insert(names, client.name)
    end
  end
  if #names == 0 then
    return ''
  end
  return ' ' .. table.concat(names, ' ')
end

local function section_opencode()
  local ok, opencode = pcall(require, 'opencode')
  if not ok then
    return ''
  end
  local ok_status, statusline = pcall(opencode.statusline)
  return ok_status and statusline or ''
end

return {
  'nvim-mini/mini.statusline',
  config = function()
    vim.o.laststatus = 3

    local group = vim.api.nvim_create_augroup('nvandyke_statusline', { clear = true })

    local set_highlights = function()
      local function get(name)
        return vim.api.nvim_get_hl(0, { name = name, link = false })
      end
      local function has_color(hl)
        return hl ~= nil and (hl.fg ~= nil or hl.bg ~= nil)
      end

      local normal = get 'Normal'
      local panel = get 'Pmenu'
      local status = get 'StatusLineNC'
      local added = get 'Added'
      local changed = get 'Changed'
      local removed = get 'Removed'
      local diag_ok = get 'DiagnosticOk'
      local diag_info = get 'DiagnosticInfo'
      local diag_error = get 'DiagnosticError'
      local error = get 'ErrorMsg'
      local comment = get 'Comment'

      if not has_color(panel) then
        panel = get 'StatusLine'
      end
      if not has_color(status) then
        status = panel
      end

      local base_bg = status.bg or panel.bg or normal.bg
      local base_fg = normal.fg or panel.fg
      local panel_bg = panel.bg or base_bg
      local panel_fg = panel.fg or base_fg
      local muted_fg = (has_color(comment) and comment.fg) or base_fg
      local added_fg = (has_color(added) and added.fg) or (has_color(diag_ok) and diag_ok.fg) or '#a7c080'
      local changed_fg = (has_color(changed) and changed.fg) or (has_color(diag_info) and diag_info.fg) or '#7aa2f7'
      local removed_fg = (has_color(removed) and removed.fg) or (has_color(diag_error) and diag_error.fg) or '#e68183'
      local error_fg = (has_color(error) and error.fg) or removed_fg

      vim.api.nvim_set_hl(0, 'MiniStatuslineDiff', { bg = panel_bg, fg = panel_fg })
      vim.api.nvim_set_hl(0, 'MiniStatuslineDiffAdded', { bg = panel_bg, fg = added_fg })
      vim.api.nvim_set_hl(0, 'MiniStatuslineDiffChanged', { bg = panel_bg, fg = changed_fg })
      vim.api.nvim_set_hl(0, 'MiniStatuslineDiffRemoved', { bg = panel_bg, fg = removed_fg })
      vim.api.nvim_set_hl(0, 'MiniStatuslineFilename', { bg = base_bg, fg = base_fg })
      vim.api.nvim_set_hl(0, 'MiniStatuslineDiagnostics', { bg = panel_bg, fg = panel_fg, bold = true })
      vim.api.nvim_set_hl(0, 'MiniStatuslineMacro', { bg = base_bg, fg = error_fg, bold = true, italic = true })
      vim.api.nvim_set_hl(0, 'MiniStatuslineInactive', { bg = base_bg, fg = muted_fg })
    end
    set_highlights()
    vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_highlights })

    vim.api.nvim_create_autocmd({ 'BufEnter', 'DirChanged', 'FocusGained' }, {
      group = group,
      callback = function()
        branch_cache.cwd = nil
      end,
    })

    require('mini.statusline').setup {
      use_icons = true,
      content = {
        active = function()
          local _, mode_hl = MiniStatusline.section_mode {}
          local branch = section_branch()
          local diff = section_diff()
          local marks = section_marks()
          local grapple = section_grapple()
          local filename = section_filename()
          local filetype = section_filetype()
          local search = section_search()
          local macro = section_macro()
          local diagnostics = MiniStatusline.section_diagnostics { trunc_width = 75 }
          local lsp = section_lsp()
          local opencode = section_opencode()

          return MiniStatusline.combine_groups {
            { hl = mode_hl, strings = { branch } },
            { hl = 'MiniStatuslineDiff', strings = { diff } },
            '%<',
            { hl = 'MiniStatuslineFilename', strings = { marks, grapple, filename, filetype } },
            '%=',
            { hl = 'MiniStatuslineFilename', strings = { search } },
            { hl = 'MiniStatuslineMacro', strings = { macro } },
            { hl = 'MiniStatuslineDiagnostics', strings = { diagnostics } },
            { hl = mode_hl, strings = { lsp, opencode } },
          }
        end,
        inactive = function()
          return MiniStatusline.combine_groups {
            { hl = 'MiniStatuslineInactive', strings = { section_filename(), section_filetype() } },
          }
        end,
      },
    }
  end,
}
