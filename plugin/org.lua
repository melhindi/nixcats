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
