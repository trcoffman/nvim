-- Frontend for T3 Code servers (https://github.com/trcoffman/t3code.nvim).
local function run(id)
  return function()
    require('t3code.commands').run(id)
  end
end

return {
  -- Local checkout for live development: edit ~/src/t3code.nvim, then :T3Reload.
  -- To go back to the published fork, replace `dir`/`name` with 'trcoffman/t3code.nvim'.
  dir = '~/src/t3code.nvim',
  name = 't3code.nvim',
  dependencies = {
    -- fork of sindrets/diffview.nvim
    'trcoffman/diffview.nvim', -- required for :T3Diff
    -- fork of folke/snacks.nvim
    'trcoffman/snacks.nvim', -- optional - pickers
    -- fork of pwntester/octo.nvim
    'trcoffman/octo.nvim', -- optional - :T3PR for GitHub pull requests
    -- fork of harrisoncramer/gitlab.nvim (see gitlab.lua)
    'gitlab.nvim', -- optional - :T3PR for GitLab merge requests
  },
  cmd = {
    'T3Commands',
    'T3Sidebar',
    'T3Threads',
    'T3Archived',
    'T3Search',
    'T3New',
    'T3Send',
    'T3Diff',
    'T3Revset',
    'T3PR',
    'T3Interrupt',
    'T3Restart',
    'T3Reload',
  },
  keys = {
    { '<leader>a', group = 'T3 Code', mode = { 'n', 'x' } },
    { '<leader>aa', run 'palette', desc = 'T3: command palette' },
    { '<leader>ao', '<cmd>T3Sidebar<cr>', desc = 'T3: sidebar' },
    { '<leader>at', '<cmd>T3Threads<cr>', desc = 'T3: threads' },
    { '<leader>a/', '<cmd>T3Search<cr>', desc = 'T3: search threads' },
    { '<leader>aA', '<cmd>T3Archived<cr>', desc = 'T3: archived threads' },
    { '<leader>an', '<cmd>T3New<cr>', desc = 'T3: new thread' },
    { '<leader>ai', run 'write', desc = 'T3: write a message' },
    {
      '<leader>as',
      function()
        require('t3code.commands').send_context(false)
      end,
      desc = 'T3: send this line',
    },
    {
      '<leader>as',
      function()
        require('t3code.commands').send_context(true)
      end,
      mode = 'x',
      desc = 'T3: send selection',
    },
    { '<leader>ax', run 'stop', desc = 'T3: stop the run' },
    { '<leader>am', run 'model', desc = 'T3: model' },
    { '<leader>aM', run 'access', desc = 'T3: access mode' },
    { '<leader>ap', run 'plan', desc = 'T3: toggle plan mode' },
    { '<leader>ad', run 'diff', desc = 'T3: review changes' },
    { '<leader>aD', run 'diff-all', desc = 'T3: review everything the thread changed' },
    { '<leader>ah', run 'history', desc = 'T3: file history' },
    { '<leader>ar', run 'revset', desc = 'T3: revset' },
    { '<leader>aP', run 'pr', desc = 'T3: pull/merge request' },
    { '<leader>aR', run 'mr-review', desc = 'T3: review merge request in gitlab.nvim' },
    { '<leader>ac', run 'panel', desc = 'T3: thread panel' },
  },
  opts = {
    picker = 'snacks',
    runtime_mode = 'auto', -- new threads; plugin default is 'approval-required' (Supervised)
  },
  config = function(_, opts)
    require('t3code').setup(opts)
    -- Development: after editing a local checkout, drop the connection and every cached t3code module, then load the edited files.
    vim.api.nvim_create_user_command('T3Reload', function()
      pcall(function()
        require('t3code').stop()
      end)
      for name in pairs(package.loaded) do
        if name == 't3code' or name:find('^t3code%.') then
          package.loaded[name] = nil
        end
      end
      -- Re-source the plugin/ file too, so edits to the :T3* commands take effect.
      vim.g.loaded_t3code = nil
      vim.cmd.source(vim.fn.expand '~/src/t3code.nvim/plugin/t3code.lua')
      require('t3code').setup(opts)
      vim.notify('t3code: reloaded', vim.log.levels.INFO)
    end, { desc = 'Reload the t3code plugin from disk' })
  end,
}
