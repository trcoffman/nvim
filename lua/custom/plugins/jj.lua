-- fork of NicolasGB/jj.nvim (audited at a3ca5ee)
return {
  'trcoffman/jj.nvim',
  dependencies = {
    -- fork of folke/snacks.nvim
    'trcoffman/snacks.nvim', -- optional - pickers
    -- fork of sindrets/diffview.nvim
    'trcoffman/diffview.nvim', -- optional - diff backend
  },
  keys = {
    { '<leader>jl', '<cmd>J log<cr>', desc = 'JJ log' },
    { '<leader>js', '<cmd>J status<cr>', desc = 'JJ status' },
    { '<leader>jd', '<cmd>J describe<cr>', desc = 'JJ describe' },
    { '<leader>jn', '<cmd>J new<cr>', desc = 'JJ new' },
    { '<leader>je', '<cmd>J edit<cr>', desc = 'JJ edit' },
    { '<leader>jc', '<cmd>J commit<cr>', desc = 'JJ commit' },
    { '<leader>jf', '<cmd>J fetch<cr>', desc = 'JJ fetch' },
    { '<leader>jp', '<cmd>J push<cr>', desc = 'JJ push' },
    { '<leader>jb', '<cmd>J bookmark<cr>', desc = 'JJ bookmark' },
    { '<leader>jh', '<cmd>J diff<cr>', desc = 'JJ diff (current file)' },
    { '<leader>jH', '<cmd>J diff_history<cr>', desc = 'JJ diff history' },
    { '<leader>ja', '<cmd>J annotate<cr>', desc = 'JJ annotate' },
    { '<leader>jo', '<cmd>J open_pr<cr>', desc = 'JJ open PR' },
    { '<leader>jr', '<cmd>J resolve<cr>', desc = 'JJ resolve conflicts' },
  },
  config = function()
    require('jj').setup {
      diff = { backend = 'diffview' },
    }
  end,
}
