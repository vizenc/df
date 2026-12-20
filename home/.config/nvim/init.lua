vim.loader.enable()

--
-- Colorscheme
--

vim.cmd.colorscheme('nithub-dark')

--
-- Options
--

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'
vim.o.clipboard = 'unnamedplus'

vim.o.undofile = true
vim.o.swapfile = false

vim.o.wrap = false
vim.o.linebreak = true
vim.o.breakindent = true
vim.o.scrolloff = 10

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.inccommand = 'split'
vim.o.updatetime = 300

vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2
vim.o.expandtab = true
vim.o.smartindent = true

vim.o.splitright = true
vim.o.splitbelow = true

vim.o.spell = true
vim.o.spelllang = 'en_us'

vim.o.number = true
vim.o.numberwidth = 1
vim.o.statuscolumn = '%l %s%C'
vim.o.signcolumn = 'yes:1'

vim.o.laststatus = 1

vim.o.cursorline = true
vim.o.cursorlineopt = 'number'

-- Uncomment these two line for pinpoint cursor
-- vim.o.cursorlineopt = 'both'
-- vim.o.cursorcolumn = true

vim.o.winborder = 'rounded'
vim.o.pumborder = 'rounded'
vim.o.pumheight = 12

vim.diagnostic.config({
  underline = true,
  -- virtual_text = true,
  signs = true,
  float = true,
  severity_sort = true,
})

--
-- Plugins
--

-- Syntax highlight
vim.pack.add({ 'https://github.com/arborist-ts/arborist.nvim' })
require('arborist').setup()

-- LSP
vim.pack.add({ 'https://github.com/neovim/nvim-lspconfig' })
vim.lsp.config('qmlls', { cmd = { 'qmlls6' } })
vim.lsp.config('vtsls', {
  settings = {
    vtsls = {
      autoUseWorkspaceTsdk = true,
    },
    typescript = {
      tsserver = {
        -- Helpful if using pnpm or a monorepo where plugins aren't at the top level
        pluginPaths = { '.' },
      },
      preferences = {
        importModuleSpecifier = 'non-relative',
      },
    },
  },
})
vim.lsp.enable({
  'lua_ls',
  'vtsls',
  'tailwindcss',
  'oxlint',
  'qmlls',
})
-- Specific formatter
vim.lsp.enable({
  'stylua',
  'oxfmt',
})
local disable_formatting = {
  lua_ls = true,
  vtsls = true,
}
vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'Disable formatting on unwanted LSPs when they attach',
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and disable_formatting[client.name] then
      client.server_capabilities.documentFormattingProvider = false
      client.server_capabilities.documentRangeFormattingProvider = false
    end
  end,
})
vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Format on save using whichever attached LSP still supports formatting',
  callback = function(args)
    if #vim.lsp.get_clients({ bufnr = args.buf, method = 'textDocument/formatting' }) > 0 then
      vim.lsp.buf.format({ bufnr = args.buf, timeout_ms = 500 })
    end
  end,
})

-- Code completion
vim.o.completeopt = 'menuone,noinsert,fuzzy'
vim.pack.add({ 'https://github.com/nvim-mini/mini.nvim' })
require('mini.completion').setup({ delay = { info = 10000000 } })

-- QOL
require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
require('mini.diff').setup({
  view = {
    style = 'sign',
    signs = { add = '┃', change = '┃', delete = '▶' },
  },
})
require('mini.files').setup()
require('mini.pick').setup()
require('mini.extra').setup()

--
-- Keymaps
--

local function open_explorer()
  if vim.bo.filetype ~= 'minifiles' then
    MiniFiles.open(vim.api.nvim_buf_get_name(0))
  end
end

vim.keymap.set('n', '<Esc>', '<Cmd>nohlsearch<CR>', { desc = 'Remove search highlight' })
vim.keymap.set('n', '<Leader>bb', '<Cmd>b #<CR>', { desc = 'Switch to other buffer' })
vim.keymap.set('n', '<leader>gg', '<Cmd>tabnew | term lazygit<CR>i', { desc = 'LazyGit' })
vim.keymap.set('n', '<leader>gt', '<Cmd>tabnew | term <CR>i', { desc = 'Terminal' })
for i = 1, 9 do
  -- stylua: ignore
  vim.keymap.set({ 'n', 't' }, '<C-Space>' .. i, '<Cmd>tabn ' .. i .. '<CR>', { desc = 'Go to tab ' .. i })
end

-- Only use this when making a colorscheme
-- vim.keymap.set('n', '<C-I>', '<Cmd>Inspect<CR>', { desc = 'Inspect highlight group under cursor' })

-- stylua: ignore start

vim.keymap.del({ 'n', 'x' }, 'gra') -- default code action
vim.keymap.del('n', 'gri') -- default implementation
vim.keymap.del('n', 'grn') -- default rename
vim.keymap.del('n', 'grr') -- default references
vim.keymap.del('n', 'grt') -- default type definition
vim.keymap.del('n', 'grx') -- default run codelens
vim.keymap.del('n', 'gO') -- default document symbol
vim.keymap.set({ 'n', 'x' }, '<Leader>ca', function() vim.lsp.buf.code_action() end, { desc = 'Code Action' })
vim.keymap.set('n', 'gI', function() MiniExtra.pickers.lsp({ scope = 'implementation' }) end, { desc = 'Goto Implementation' })
vim.keymap.set('n', '<Leader>cr', function() vim.lsp.buf.rename() end, { desc = 'Rename' })
vim.keymap.set('n', 'gr', function() MiniExtra.pickers.lsp({ scope = 'references' }) end, { desc = 'References' })
vim.keymap.set('n', 'gy', vim.lsp.buf.type_definition, { desc = 'Goto Type Definition' })
vim.keymap.set('n', '<leader>cc', vim.lsp.codelens.run, { desc = 'Run Codelens' })
vim.keymap.set('n', '<leader>ss', function() MiniExtra.pickers.lsp({ scope = 'document_symbol' }) end, { desc = 'LSP Symbols' })

vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = 'Goto Definition' })
vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, { desc = 'Goto Declaration' })
vim.keymap.set('n', '<leader>sS', function() MiniExtra.pickers.lsp({ scope = 'workspace_symbol_live' }) end, { desc = 'LSP Workspace Symbols' })
vim.keymap.set('n', 'K', function() vim.lsp.buf.hover({ max_width = 83, max_height = 15 }) end, { desc = 'LSP Hover' })
vim.keymap.del({ 's', 'i' }, '<C-S>') -- default signature help
vim.keymap.set({ 's', 'i', 'n' }, '<C-K>', vim.lsp.buf.signature_help, { desc = 'LSP Signature Help' })
vim.keymap.set('n', '<leader>pU', function() vim.pack.update() end, { desc = 'Update plugins' })

-- MiniFiles
vim.keymap.set('n', '<leader>e', open_explorer, { desc = 'Open Explorer' })

-- MiniPick & MiniExtra Keymaps
vim.keymap.set('n', '<leader><space>', function() MiniPick.builtin.files() end, { desc = 'Find Files' })
vim.keymap.set('n', '<leader>,', function() MiniPick.builtin.buffers() end, { desc = 'Buffers' })
vim.keymap.set('n', '<leader>/', function() MiniPick.builtin.grep_live() end, { desc = 'Grep' })
vim.keymap.set('n', '<leader>:', function() MiniExtra.pickers.history({ scope = ':' }) end, { desc = 'Command History' })
vim.keymap.set({ 'n', 'x' }, '<leader>sw', function() MiniPick.builtin.grep({ pattern = vim.fn.expand('<cword>') }) end, { desc = 'Word under cursor' })
vim.keymap.set('n', '<leader>sh', function() MiniPick.builtin.help() end, { desc = 'Help Pages' })
vim.keymap.set('n', '<leader>sH', function() MiniExtra.pickers.hl_groups() end, { desc = 'Highlights' })
vim.keymap.set('n', '<leader>sM', function() MiniExtra.pickers.manpages() end, { desc = 'Man Pages' })
vim.keymap.set('n', '<leader>sk', function() MiniExtra.pickers.keymaps() end, { desc = 'Keymaps' })
vim.keymap.set('n', '<leader>sd', function() MiniExtra.pickers.diagnostic() end, { desc = 'Diagnostics' })
vim.keymap.set('n', '<leader>sq', function() MiniExtra.pickers.list({ scope = 'quickfix' }) end, { desc = 'Quickfix List' })

-- stylua: ignore end

--
-- Auto commands
--

-- From `:h lua-guide-autocommand-create`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Briefly highlight yanked text',
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Remove trailing whitespace on save',
  callback = function()
    local last_pos = vim.fn.getpos('.')
    vim.cmd([[%s/\s\+$//e]])
    vim.fn.setpos('.', last_pos)
  end,
})

vim.api.nvim_create_autocmd('TermOpen', {
  desc = 'Disable spellcheck and search highlight in terminal',
  callback = function()
    vim.opt_local.spell = false
    vim.schedule(function()
      vim.cmd.nohlsearch()
    end)
  end,
})

vim.api.nvim_create_autocmd('TermClose', {
  desc = 'Delete terminal buffer and switch to tab 1 if the process exits cleanly',
  callback = function(args)
    if vim.v.event.status == 0 and vim.api.nvim_buf_is_valid(args.buf) then
      vim.api.nvim_buf_delete(args.buf, { force = true })
      vim.cmd('tabn 1')
    end
  end,
})

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    vim.lsp.document_color.enable(false, { bufnr = ev.buf })
  end,
})

--
-- User commands
--

vim.api.nvim_create_user_command('Uindent', function(opts)
  local size = tonumber(opts.args)
  vim.o.tabstop = size
  vim.o.softtabstop = size
  vim.o.shiftwidth = size
  print('Indentation set to ' .. size)
end, { nargs = 1 })
