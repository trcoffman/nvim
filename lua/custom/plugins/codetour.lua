return {
  -- fork of microsoft/codetour (the Neovim plugin lives alongside the VS Code extension)
  'trcoffman/codetour',
  dependencies = {
    -- fork of MeanderingProgrammer/render-markdown.nvim
    'trcoffman/render-markdown.nvim',
  },
  -- Load at startup so tour markers and the "take a tour?" prompt work.
  event = 'VeryLazy',
  cmd = 'CodeTour',
  opts = {},
  config = function(_, opts)
    require('codetour').setup(opts)
    require('which-key').add {
      { '<leader>T', group = 'CodeTour', mode = { 'n', 'x' } },
    }
  end,
  keys = {
    -- Taking tours
    { '<leader>Ts', '<cmd>CodeTour start<cr>', desc = 'Start tour' },
    { '<leader>Tt', '<cmd>CodeTour tree<cr>', desc = 'Toggle tour tree' },
    { '<leader>Tn', '<cmd>CodeTour next<cr>', desc = 'Next step' },
    { '<leader>Tp', '<cmd>CodeTour prev<cr>', desc = 'Previous step' },
    { '<leader>Tr', '<cmd>CodeTour resume<cr>', desc = 'Resume tour (show current step)' },
    { '<leader>Tx', '<cmd>CodeTour end<cr>', desc = 'End tour' },
    { '<leader>Tl', '<cmd>CodeTour links<cr>', desc = 'Pick a link in the current step' },
    { '<leader>Tm', '<cmd>CodeTour start_at_marker<cr>', desc = 'Start tour at marker on this line' },
    { '<leader>TM', '<cmd>CodeTour toggle_markers<cr>', desc = 'Toggle tour markers' },
    { '<leader>To', '<cmd>CodeTour open_file<cr>', desc = 'Open tour file' },

    -- Recording and editing tours
    { '<leader>TR', '<cmd>CodeTour record<cr>', desc = 'Record new tour' },
    { '<leader>Te', '<cmd>CodeTour edit<cr>', desc = 'Edit tour' },
    { '<leader>Ta', '<cmd>CodeTour add_step<cr>', desc = 'Add step for this line' },
    { '<leader>Ta', ':CodeTour add_step<cr>', mode = 'x', silent = true, desc = 'Add step for selection' },
    { '<leader>Tc', '<cmd>CodeTour add_content_step<cr>', desc = 'Add content step' },
    { '<leader>Td', '<cmd>CodeTour add_directory_step<cr>', desc = 'Add directory step' },
  },
}
