-- GitLab merge requests: review, discussions, approvals, pipelines, merging.
-- t3code.nvim's :T3PR opens a thread's merge request here (see t3code.lua).
--
-- Auth: gitlab.nvim needs a personal access token with the `api` scope (glab's OAuth login
-- doesn't work: the server sends tokens as PRIVATE-TOKEN). It is read from $GITLAB_TOKEN, else
-- from the macOS keychain item "gitlab.nvim":
--   security add-generic-password -U -a "$USER" -s gitlab.nvim -w
-- The GitLab instance is taken from the repository's `origin` remote (default gitlab.com).

--- The host of the current repository's remote, when it looks like a GitLab instance.
local function remote_host()
  local out = vim.system({ 'git', 'remote', 'get-url', 'origin' }, { text = true }):wait()
  if out.code ~= 0 then
    return nil
  end
  local url = vim.trim(out.stdout)
  return url:match '^%a[%w+.-]*://[^@/]*@?([^/:]+)' or url:match '^[^@]+@([^:]+):'
end

local function auth_provider()
  local host = remote_host()
  local gitlab_url = (host and host ~= 'github.com') and ('https://' .. host) or 'https://gitlab.com'
  local token = os.getenv 'GITLAB_TOKEN'
  if not token or token == '' then
    local out = vim.system({ 'security', 'find-generic-password', '-a', vim.env.USER, '-s', 'gitlab.nvim', '-w' }, { text = true }):wait()
    token = out.code == 0 and vim.trim(out.stdout) or nil
  end
  if not token or token == '' then
    vim.notify('gitlab.nvim: no token; set $GITLAB_TOKEN or the "gitlab.nvim" keychain item', vim.log.levels.WARN)
    return nil, gitlab_url, nil
  end
  return token, gitlab_url, nil
end

return {
  -- fork of harrisoncramer/gitlab.nvim. Local checkout while the open_merge_request and
  -- detached-HEAD (jj) changes on branch t3code-detached-head are unpublished; afterwards use
  -- 'trcoffman/gitlab.nvim' instead of `dir`/`name`.
  dir = '~/src/gitlab.nvim',
  name = 'gitlab.nvim',
  dependencies = {
    -- fork of MunifTanjim/nui.nvim
    'trcoffman/nui.nvim',
    -- fork of sindrets/diffview.nvim
    'trcoffman/diffview.nvim',
    -- fork of nvim-tree/nvim-web-devicons
    'trcoffman/nvim-web-devicons',
  },
  -- Loaded after startup so its `gl…` keymaps exist; the Go server (needs `go`) is built once.
  event = 'VeryLazy',
  opts = {
    auth_provider = auth_provider,
  },
}
