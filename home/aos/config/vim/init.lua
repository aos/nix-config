-- Load lazy.nvim
local lazypath = vim.fn.stdpath("data") .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.runtimepath:prepend(lazypath)

vim.opt.number = true
vim.opt.wrap = true
vim.opt.showmode = true
vim.opt.title = true
vim.opt.hidden = true
vim.opt.autoread = true

vim.opt.cursorline = true
vim.opt.backspace = 'indent,eol,start'

vim.opt.sts = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true

vim.opt.hlsearch = true
vim.opt.ignorecase = true
vim.opt.incsearch = true
vim.opt.smartcase = true
vim.opt.inccommand = 'nosplit'

vim.opt.path:append('**')

-- Set up undodir
vim.opt.swapfile = false
vim.opt.backup = false
local undodir = vim.fn.stdpath('data') .. '/undo'
vim.fn.mkdir(undodir, 'p')
vim.opt.undodir = undodir
vim.opt.undofile = true
vim.opt.undolevels = 10000

vim.opt.cp = false
vim.opt.completeopt = 'menuone,noinsert,noselect,preview'

vim.g.mapleader = ','

require("lazy").setup({
  pkg = {
    sources = {
      "lazy",
      "packspec",
    }
  },
  rocks = {
    enabled = false,
  },
  dev = {
    path = '~/src',
    fallback = true,
  },
  spec = {
    'neovim/nvim-lspconfig',
    { 'nvim-treesitter/nvim-treesitter', branch = 'main', lazy = false, build = ':TSUpdate' },
    { 'nvim-treesitter/nvim-treesitter-textobjects', branch = 'main' },
    'folke/snacks.nvim',
    'tpope/vim-fugitive',
    'tpope/vim-surround',
    'tpope/vim-unimpaired',
    { 'julienvincent/hunk.nvim', cmd = { 'DiffEditor' }, dependencies = { 'MunifTanjim/nui.nvim' }, opts = {} },
    { 'aos/obs.nvim',
      dev = true,
      opts = {
        map = { model = 'openai-codex/gpt-6.2-sol', thinking = 'high' },
        search = {
          model = 'openrouter/deepseek/deepseek-v4.1-flash-1017',
          thinking = 'low',
        },
      }
    },
    -- colorscheme
    'aos/vim-ascetic',
  },
})

vim.opt.termguicolors = true
vim.opt.background = 'dark'
vim.cmd.colorscheme('ascetic')

vim.keymap.set('i', 'jk', '<Esc>')

vim.keymap.set('n', 'H', '^')
vim.keymap.set('n', 'L', '$')
vim.keymap.set('o', 'L', '$')
vim.keymap.set('v', 'H', '^')
vim.keymap.set('v', 'L', 'g_')

vim.keymap.set(
  'n', 'k',
  function() return vim.v.count == 0 and 'gk' or 'k' end,
  { expr = true, silent = true }
)
vim.keymap.set(
  'n', 'j',
  function() return vim.v.count == 0 and 'gj' or 'j' end,
  { expr = true, silent = true }
)

vim.keymap.set('n', '<Esc>', ':noh<CR><Esc>', { silent = true })
vim.keymap.set('n', '<BS>', '<C-^>')
vim.keymap.set('n', '<C-p>', '<Tab>')

-- Copy/paste to/from system clipboard
vim.keymap.set('n', '<Leader>y', '"+y')
vim.keymap.set('v', '<Leader>y', '"+y')
vim.keymap.set('n', '<Leader>p', '"+p')
vim.keymap.set('v', '<Leader>p', '"+p')

-- Delete trailing whitespace
vim.keymap.set('n', '<Leader>wd', ':%s/\\s\\+$//e<CR>', { silent = true })

-- Use <Tab> and <S-Tab> to navigate through popup menu
vim.keymap.set('i', '<Tab>', function() return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>' end, { expr = true })
vim.keymap.set('i', '<S-Tab>', function() return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>' end, { expr = true })
-- Set preview window to bottom
vim.opt.splitbelow = true
-- Set preview window to right
vim.opt.splitright = true
-- Autoclose preview window when done selecting
vim.api.nvim_create_autocmd({ 'InsertLeave', 'CompleteDone' }, {
  pattern = '*',
  callback = function()
    if vim.fn.pumvisible() == 0 then
      vim.cmd('silent! pclose')
    end
  end
})

-- Tree-sitter based folding
vim.opt.foldenable = false -- start file unfolded
vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
-- Prefer LSP folding if server supports it
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client:supports_method('textDocument/foldingRange') then
      local win = vim.api.nvim_get_current_win()
      vim.wo[win][0].foldexpr = 'v:lua.vim.lsp.foldexpr()'
    end
  end,
})

-- Fold mappings
vim.keymap.set('n', '<Space>', 'za')
vim.keymap.set('n', '<Leader><Space>', function()
  return vim.opt.foldlevel:get() > 0 and 'zM' or 'zR'
end, { expr = true })

-- :RepoLink — copy permalink to clipboard via snacks.gitbrowse
vim.api.nvim_create_user_command(
  'RepoLink',
  function()
    Snacks.gitbrowse.open({
      what = "permalink",
      open = function(url)
        vim.fn.setreg('+', url)
        vim.notify(url, vim.log.levels.INFO)
      end,
    })
  end,
  { range = true, desc = 'Copy permalink to clipboard' }
)

-- :CopyPath — copy full file path to clipboard
vim.api.nvim_create_user_command(
  'CopyPath',
  function()
    local path = vim.fn.expand('%:p')
    vim.fn.setreg('+', path)
    vim.notify(path, vim.log.levels.INFO)
  end,
  { desc = 'Copy full file path to clipboard' }
)

-- :Theme
vim.api.nvim_create_user_command(
  'Theme',
  function()
    if(vim.opt.background:get() == 'dark')
    then
      vim.g.ascetic_transparent_bg = 0
      vim.opt.background = 'light'
    else
      vim.g.ascetic_transparent_bg = 1
      vim.opt.background = 'dark'
    end
  end,
  {bang = true, desc = 'Toggle dark/light theme'}
)

-- highlight on yank
vim.api.nvim_create_autocmd('TextYankPost', {
  pattern = '*',
  group = vim.api.nvim_create_augroup('YankHighlight', {clear = true}),
  callback = function()
    vim.highlight.on_yank()
  end
})

-- Snacks.picker
vim.api.nvim_set_hl(0, "SnacksPickerDir", { link = "Comment" })

require('snacks').setup({
  input = { enabled = true },
  explorer = { enabled = true },
  picker = {
    sources = {
      files = {
        follow = true,
        hidden = true,
      },
      grep = {
        follow = true,
        hidden = true,
      },
      explorer = { hidden = true },
    },
    win = {
      input = {
        keys = {
          ['<C-o>'] = { 'toggle_preview', mode = { 'i', 'n' } },
        },
      },
      list = {
        keys = {
          ['<C-o>'] = 'toggle_preview',
        },
      },
    },
  },
})

-- Set up directory local shada for jumplists
local function set_shada_file()
  local git_root = require("snacks").git.get_root()
  local dir = git_root ~= nil and git_root or vim.fn.getcwd()
  local shada_file = vim.fs.joinpath(vim.fn.stdpath("state"), "shada", vim.fn.fnamemodify(dir, ":t") .. ".shada")
  vim.o.shadafile = shada_file
end
set_shada_file()

local function jj_files()
  Snacks.picker.pick({
    title = "Jujutsu Files",
    finder = function(opts, ctx)
      local cwd = vim.fs.normalize(opts.cwd or vim.fn.getcwd(0))
      return require("snacks.picker.source.proc").proc(
        ctx:opts({
          cmd = "jj",
          args = { "file", "list", "--no-pager" },
          transform = function(item)
            item.cwd = cwd
            item.file = item.text
          end,
        }),
        ctx
      )
    end,
    format = "file",
    show_empty = true,
  })
end

local function vcs_picker()
  local jj = vim.system({ "jj", "root" }, { text = true }):wait()
  if jj.code == 0 then
    return jj_files()
  end

  local git = vim.system({ "git", "rev-parse", "--git-dir" }, { text = true }):wait()
  if git.code == 0 then
    return Snacks.picker.git_files()
  end

  Snacks.picker.files()
end

-- Picker shortcuts
local pick_opts = { silent = true }
vim.keymap.set('n', '-', function() Snacks.picker.explorer() end, pick_opts)
vim.keymap.set('n', '<Tab>', function() Snacks.picker.buffers() end, pick_opts)
vim.keymap.set('n', '<leader>ff', vcs_picker, pick_opts)
vim.keymap.set('n', '<leader>fg', function() Snacks.picker.grep() end, pick_opts)
vim.keymap.set('n', '<leader>fc', function() Snacks.picker.git_log() end, pick_opts)
vim.keymap.set('n', '<leader>fb', function() Snacks.picker.git_log_file() end, pick_opts)

-- Treesitter: install parsers + enable per-filetype features (main branch API)
local ts_ensure = {
  'bash', 'c', 'cpp', 'css', 'diff', 'dockerfile', 'elixir', 'fish', 'go',
  'gomod', 'gosum', 'html', 'javascript', 'json', 'lua', 'luadoc',
  'make', 'markdown', 'markdown_inline', 'nix', 'python', 'query', 'regex',
  'ruby', 'rust', 'svelte', 'terraform', 'toml', 'tsx', 'typescript', 'vim',
  'vimdoc', 'yaml', 'zig'
}
do
  local ok, ts = pcall(require, 'nvim-treesitter')
  if ok then
    local installed = require('nvim-treesitter.config').get_installed()
    local missing = vim.iter(ts_ensure)
      :filter(function(p) return not vim.tbl_contains(installed, p) end)
      :totable()
    if #missing > 0 then ts.install(missing) end
  end
end

local ts_indent_disable = { yaml = true, elixir = true }
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    pcall(vim.treesitter.start)
    if not ts_indent_disable[args.match] then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- Textobjects (main branch API)
require('nvim-treesitter-textobjects').setup({
  select = { lookahead = true },
  move = { set_jumps = true },
})
local sel = require('nvim-treesitter-textobjects.select').select_textobject
vim.keymap.set({ 'x', 'o' }, 'af', function() sel('@function.outer', 'textobjects') end)
vim.keymap.set({ 'x', 'o' }, 'if', function() sel('@function.inner', 'textobjects') end)
vim.keymap.set({ 'x', 'o' }, 'ac', function() sel('@class.outer', 'textobjects') end)
vim.keymap.set({ 'x', 'o' }, 'ic', function() sel('@class.inner', 'textobjects') end)

-- LSP global
-- Remove sign column for Lsp diagnostics and recolor the number instead
vim.opt.signcolumn = "no"
vim.o.winborder = 'rounded'

vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = 'E',
      [vim.diagnostic.severity.WARN] = 'W',
      [vim.diagnostic.severity.INFO] = 'I',
      [vim.diagnostic.severity.HINT] = 'H',
    },
    numhl = {
      [vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
      [vim.diagnostic.severity.WARN] = 'DiagnosticSignWarn',
      [vim.diagnostic.severity.INFO] = 'DiagnosticSignInfo',
      [vim.diagnostic.severity.HINT] = 'DiagnosticSignHint',
    },
    linehl = {
      [vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
      [vim.diagnostic.severity.WARN] = 'DiagnosticSignWarn',
      [vim.diagnostic.severity.INFO] = 'DiagnosticSignInfo',
      [vim.diagnostic.severity.HINT] = 'DiagnosticSignHint',
    },
  }
})

-- omnifunc/formatexpr are set automatically by Nvim on LSP attach (0.11+).
-- Default keymaps (K hover, grr references, grn rename, gra code action,
-- gri implementation, gO document symbols, <C-s> signature) are built in.

-- LSP keymaps
Snacks.keymap.set('n', 'gd', function() Snacks.picker.lsp_definitions() end, {
  lsp = { method = 'textDocument/definition' }, desc = 'Go to definition',
})
Snacks.keymap.set('n', 'gr', function() Snacks.picker.lsp_references() end, {
  lsp = { method = 'textDocument/references' }, desc = 'References',
})
Snacks.keymap.set('n', 'gk', function() vim.diagnostic.open_float({ scope = 'line' }) end, {
  lsp = {}, desc = 'Line diagnostics',
})
Snacks.keymap.set('n', '<C-k>', function() vim.diagnostic.jump({ count = -1, float = true }) end, {
  lsp = {}, desc = 'Previous diagnostic',
})
Snacks.keymap.set('n', '<C-j>', function() vim.diagnostic.jump({ count = 1, float = true }) end, {
  lsp = {}, desc = 'Next diagnostic',
})

local lsp_on_attach = function(client)
  vim.api.nvim_create_user_command('Fmt', function() vim.lsp.buf.format() end, {})
  -- Only create Imports command if server supports it
  if client.config.imports_command then
    vim.api.nvim_create_user_command(
      'Imports',
      function()
        vim.lsp.buf.code_action({
          context = {only = {"source.organizeImports"}}, apply=true
        })
      end,
      {}
    )
  end
end

local lsp_defaults = {
  on_attach = lsp_on_attach,
  flags = {
    debounce_text_changes = 200,
  },
}

local lsp_servers = {
  ['ty'] = {},
  ['rust_analyzer'] = {
    settings = {
      ["rust-analyzer"] = {
        cargo = {
          allFeatures = true,
        },
        procMacro = {
          enable = true,
        },
        rustfmt = {
          enableRangeFormatting = true,
        },
      }
    }
  },
  ['terraformls'] = {},
  ['ts_ls'] = {},
  ['svelte'] = {},
  ['gopls'] = {
    imports_command = true,
  },
  ['elixirls'] = {
    cmd = { 'elixir-ls' },
  },
  ['zls'] = {},
  ['shopify'] = {
    cmd = { 'shopify', 'theme', 'language-server' },
    filetypes = { 'liquid' },
    root_markers = { '.shopify', '.git' },
    on_demand = true,
  }
}

for server, config in pairs(lsp_servers) do
  local full_config = vim.tbl_deep_extend("force", lsp_defaults, config)
  vim.lsp.config(server, full_config)
end

local auto_enabled = {}
for server, config in pairs(lsp_servers) do
  if not config.on_demand then
    table.insert(auto_enabled, server)
  end
end

vim.lsp.enable(auto_enabled)
