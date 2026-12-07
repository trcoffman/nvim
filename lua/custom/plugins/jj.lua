-- fork of NicolasGB/jj.nvim (audited at a3ca5ee)
return {
  'trcoffman/jj.nvim',
  dependencies = {
    -- fork of folke/snacks.nvim
    'trcoffman/snacks.nvim', -- optional - pickers
    -- fork of sindrets/diffview.nvim
    'trcoffman/diffview.nvim', -- optional - diff backend
  },
  config = function()
    require('jj').setup {
      diff = { backend = 'diffview' },
    }
  end,
}
