-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Clear highlights on search when pressing <Esc> in normal mode
--  See `:help hlsearch`
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })
vim.keymap.set('n', '<leader>ttd', function()
  if vim.diagnostic.is_enabled() then
    vim.diagnostic.enable(false)
  else
    vim.diagnostic.enable(true)
  end
end, { desc = '[T]oggle [D]iagnostics' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })
-- Send literal escape to terminal; C-[ no longer works in nvim 0.11+ due to Esc equivalence
vim.keymap.set('t', '<C-[>', function()
  local chan = vim.bo.channel
  if chan ~= 0 then
    vim.api.nvim_chan_send(chan, '\27')
  end
end, { desc = 'Send literal escape to terminal' })

-- TIP: Disable arrow keys in normal mode
-- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
-- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
-- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
-- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Custom: File management keymaps
vim.keymap.set('n', '<Leader>fs', ':w<CR>', { desc = '[S]ave file' })
vim.keymap.set('n', '<Leader>fD', ':Remove!<CR>', { desc = '[D]elete current file' })

-- Custom: Buffer management keymaps
vim.keymap.set('n', '<Leader>bd', ':bd<CR>', { desc = '[D]elete buffer' })

-- Custom: Tab management keymaps
vim.keymap.set('n', '<Leader>tn', '<cmd>tabnew<CR>', { desc = '[T]ab [N]ew' })
vim.keymap.set('n', '<Leader>tq', '<cmd>tabclose<CR>', { desc = '[T]ab [Q]uit' })
vim.keymap.set('n', '<Leader>to', '<cmd>tabonly<CR>', { desc = '[T]ab [O]nly (close other tabs)' })

-- Custom: jjui in a vertical kitty split at nvim's cwd.
-- The split is the jjui process's own window, so it closes when jjui quits.
vim.keymap.set('n', '<Leader>jj', function()
  local kitty = vim.fn.exepath 'kitty'
  if kitty == '' then
    kitty = '/Applications/kitty.app/Contents/MacOS/kitty'
  end
  local jjui = vim.fn.exepath 'jjui'
  local window_id = vim.env.KITTY_WINDOW_ID
  if not window_id or not vim.env.KITTY_LISTEN_ON or jjui == '' then
    vim.notify('jjui split needs nvim running in kitty with remote control and jjui installed', vim.log.levels.ERROR)
    return
  end
  -- `vsplit` only splits side by side in the `splits` layout; switch this tab to it first.
  vim.system({ kitty, '@', 'goto-layout', '--match', 'id:' .. window_id, 'splits' }):wait()

  vim.system({
    kitty, '@', 'launch',
    '--match', 'id:' .. window_id,
    '--location', 'vsplit',
    '--cwd', vim.fn.getcwd(),
    -- kitty's launched process gets a minimal PATH; jjui needs `jj` from it.
    '--env', 'PATH=' .. vim.env.PATH,
    -- Nor does it get EDITOR/VISUAL from the shell rc, so jj would fall back to nano/pico.
    '--env', 'EDITOR=' .. (vim.env.EDITOR or 'nvim'),
    '--env', 'VISUAL=' .. (vim.env.VISUAL or vim.env.EDITOR or 'nvim'),
    jjui,
  }, { text = true }, function(res)
    if res.code ~= 0 then
      vim.schedule(function()
        vim.notify('kitty @ launch failed: ' .. (res.stderr or ''), vim.log.levels.ERROR)
      end)
    end
  end)
end, { desc = 'JJUI in kitty split' })

-- Get jumplist working
vim.keymap.set('n', '<C-I>', '<C-I>', { desc = 'Move forward in jumplist' })
