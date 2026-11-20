-- Choose the formatter for web-family files (JS/TS, JSON, CSS, Markdown, ...)
-- from the project the buffer lives in, so a repo that uses oxfmt or Biome
-- isn't reformatted by Prettier, and vice versa.
--
-- The nearest directory containing a formatter config wins, so nested
-- packages in a monorepo can override the root. When no config is found,
-- the historical default (prettierd for a few core filetypes) applies.

local M = {}

local uv = vim.uv or vim.loop

-- Checked in order within a directory; the first match decides.
local formatter_configs = {
  {
    formatter = 'oxfmt',
    -- https://oxc.rs/docs/guide/usage/formatter/config.html
    files = { '.oxfmtrc.json', '.oxfmtrc.jsonc', 'oxfmt.config.ts' },
  },
  {
    formatter = 'biome',
    files = { 'biome.json', 'biome.jsonc' },
  },
  {
    formatter = 'prettierd',
    -- https://prettier.io/docs/configuration
    files = {
      '.prettierrc',
      '.prettierrc.json',
      '.prettierrc.json5',
      '.prettierrc.yml',
      '.prettierrc.yaml',
      '.prettierrc.toml',
      '.prettierrc.js',
      '.prettierrc.cjs',
      '.prettierrc.mjs',
      '.prettierrc.ts',
      '.prettierrc.cts',
      '.prettierrc.mts',
      'prettier.config.js',
      'prettier.config.cjs',
      'prettier.config.mjs',
      'prettier.config.ts',
      'prettier.config.cts',
      'prettier.config.mts',
    },
  },
}

-- Filetypes each formatter can handle. A detected formatter is only used for
-- the filetypes it supports; other filetypes fall through to the default.
local all_web = {
  'javascript',
  'javascriptreact',
  'typescript',
  'typescriptreact',
  'json',
  'jsonc',
  'json5',
  'markdown',
  'mdx',
  'css',
  'scss',
  'less',
  'html',
  'vue',
  'yaml',
  'graphql',
}

local supported_filetypes = {
  oxfmt = all_web,
  biome = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'json', 'jsonc', 'css', 'graphql' },
  prettierd = all_web,
}

-- Used outside of any project with a formatter config.
local default_formatters = {
  javascript = { 'prettierd' },
  javascriptreact = { 'prettierd' },
  typescript = { 'prettierd' },
  typescriptreact = { 'prettierd' },
  json = { 'prettierd' },
  jsonc = { 'prettierd' },
  markdown = { 'prettierd' },
}

M.filetypes = all_web

local function exists(path)
  return uv.fs_stat(path) ~= nil
end

-- Prettier also reads its config from a "prettier" key in package.json.
local function package_json_has_prettier(dir)
  local path = dir .. '/package.json'
  local file = io.open(path, 'r')
  if not file then
    return false
  end
  local content = file:read '*a'
  file:close()
  if not content:find('"prettier"', 1, true) then
    return false
  end
  local ok, data = pcall(vim.json.decode, content)
  return ok and type(data) == 'table' and data.prettier ~= nil
end

local function formatter_in_dir(dir)
  for _, config in ipairs(formatter_configs) do
    for _, name in ipairs(config.files) do
      if exists(dir .. '/' .. name) then
        return config.formatter
      end
    end
  end
  if package_json_has_prettier(dir) then
    return 'prettierd'
  end
  return nil
end

---Returns the formatter configured by the nearest project config above `path`.
---@param path string
---@return string|nil
function M.detect(path)
  local dir = vim.fs.dirname(path)
  while dir do
    local formatter = formatter_in_dir(dir)
    if formatter then
      return formatter
    end
    local parent = vim.fs.dirname(dir)
    if parent == dir then
      return nil
    end
    dir = parent
  end
  return nil
end

---Conform `formatters_by_ft` entry for web-family filetypes.
---@param bufnr integer
---@return string[]
function M.formatters_for_buffer(bufnr)
  local filetype = vim.bo[bufnr].filetype
  local name = vim.api.nvim_buf_get_name(bufnr)
  local path = name ~= '' and name or (uv.cwd() .. '/_')

  local formatter = M.detect(path)
  if formatter and vim.tbl_contains(supported_filetypes[formatter], filetype) then
    return { formatter }
  end
  return default_formatters[filetype] or {}
end

return M
