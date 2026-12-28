if not nixCats('org') then
  return
end

local org_directory = vim.fn.expand('~/git/org')
local todo_file = org_directory .. '/todo.org'

require('org').setup({
  org_directory = org_directory,
  agenda_files = { todo_file },
  default_notes_file = todo_file,
  extensions = {
    roam = {
      directory = org_directory .. '/roam',
      picker = 'snacks',
      link_auto_replace = false,
      dailies = {
        capture_templates = {
          d = {
            description = 'default',
            type = 'entry',
            target = '%<%Y-%m-%d>.org',
            -- Goto today uses the header when it creates a file.
            head = [[
#+title: %<%Y-%m-%d>

* TODO Misc/Admin
** TODO Organize ToDos
** TODO Config/Setup Improvement
** TODO Syncs/Meetings
]],
            template = '* %?',
          },
        },
      },
    },
  },
  mappings = {
    global = {
      roam_dailies_goto_today = '<leader>ndt',
      roam_node_find = '<leader>nrf',
      roam_node_insert = '<leader>nri',
      roam_buffer_toggle = '<leader>nrr',
      roam_capture = '<leader>nrn',
    },
  },
})

vim.keymap.set('n', '<leader>nt', function()
  vim.cmd.edit(todo_file)
end, { desc = 'Open TODO file' })

local function markdown_to_org(markdown)
  if not markdown:find('%S') then
    vim.notify('No Markdown to convert', vim.log.levels.WARN)
    return
  end
  if vim.fn.executable('pandoc') == 0 then
    vim.notify('Pandoc is required to convert Markdown to Org', vim.log.levels.ERROR)
    return
  end

  local result = vim.system({ 'pandoc', '-f', 'markdown-auto_identifiers', '-t', 'org', '--wrap=preserve' }, {
    stdin = markdown,
    text = true,
  }):wait()
  if result.code ~= 0 then
    vim.notify('Pandoc conversion failed: ' .. vim.trim(result.stderr), vim.log.levels.ERROR)
    return
  end

  local org = result.stdout:gsub('%s+$', '')
  if org ~= '' then
    return vim.split(org, '\n', { plain = true })
  end
end

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('NixCatsOrgMarkdown', { clear = true }),
  pattern = 'org',
  callback = function(event)
    local opts = { buffer = event.buf, desc = 'Markdown as Org' }
    vim.keymap.set('n', '<leader>im', function()
      local org = markdown_to_org(vim.fn.getreg('+'))
      if org then
        vim.api.nvim_put(org, 'l', true, true)
      end
    end, opts)

    vim.keymap.set('x', '<leader>im', function()
      local mode = vim.fn.mode()
      if mode ~= 'v' and mode ~= 'V' then
        vim.notify('Select a characterwise or linewise region to convert Markdown', vim.log.levels.WARN)
        return
      end

      local anchor, cursor = vim.fn.getpos('v'), vim.fn.getpos('.')
      local selection = vim.fn.getregion(anchor, cursor, { type = mode })
      local org = markdown_to_org(table.concat(selection, '\n'))
      if not org then
        return
      end

      local region = vim.fn.getregionpos(anchor, cursor, { type = mode, eol = true })
      local start_pos, last_line_start = region[1][1], region[#region][1]
      vim.cmd.normal({ args = { vim.keycode('<Esc>') }, bang = true })

      if mode == 'V' then
        vim.api.nvim_buf_set_lines(event.buf, start_pos[2] - 1, last_line_start[2], false, org)
      else
        local last_line = last_line_start[2]
        local end_col = math.min(last_line_start[3] - 1 + #selection[#selection], #vim.fn.getline(last_line))
        vim.api.nvim_buf_set_text(event.buf, start_pos[2] - 1, start_pos[3] - 1, last_line - 1, end_col, org)
      end
    end, opts)
  end,
})
