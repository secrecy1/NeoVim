-- Global Settings (Skib)
vim.opt.clipboard = "unnamedplus" -- Clipboard works with yank/put via the '+' register
vim.g.mapleader = " "              -- Set space as the global leader key
vim.opt.number = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.autoindent = true
--  Color Scheme Setting 
-- We are using Neovim's default theme.
-- This section sets up the lazy.nvim package manager
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)
-- The line that caused the error has been removed. The plugin path is correctly set above.

-- Define the plugins to install and configure
require("lazy").setup({
     -- === Tokyo Night Colorscheme ===
        {
      "folke/tokyonight.nvim",
      lazy = false,      -- load immediately
      priority = 1000,   -- load before other plugins
      config = function()
      vim.cmd.colorscheme("tokyonight-night")
      end,
    },
    
{
      "mg979/vim-visual-multi",
      branch = "master",
      init = function()
        -- Optional: make it feel more VS Code–like
        vim.g.VM_default_mappings = 1
        vim.g.VM_maps = {
          ["Find Under"]         = "<C-S-d>",
          ["Find Subword Under"] = "<C-S-d>",
        }
      end,
    },

    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
          -- This 'pcall' stops the error from blocking your startup
          local ok, configs = pcall(require, "nvim-treesitter.configs")
          if not ok then return end

          configs.setup({
            ensure_installed = { "python", "java", "lua", "vim", "vimdoc" },
            highlight = { 
              enable = true, 
            },
            indent = { enable = true },
          })
        end,
      },
      {
      "lukas-reineke/indent-blankline.nvim",
      main = "ibl",
      opts = {
        indent = {
          char = "│",
        },
        scope = {
          enabled = true,   -- highlights current indent scope
        },
      },
    },
  -- === Oil.nvim (File Explorer in the current buffer) ===
  {
    'stevearc/oil.nvim',
    -- Use 'VeryLazy' to ensure the plugin is loaded and dependencies are ready before configuring
    event = "VeryLazy", 
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      -- CRITICAL FIX: Explicitly call setup() to ensure all internal components are initialized
      require("oil").setup({})
      -- Keymap to open Oil in the current buffer (replacing the buffer with the file explorer)
      vim.keymap.set("n", "-", require("oil").open, { desc = "Open parent directory with Oil" })
    end
  },

  -- === Neo-tree (Traditional Side-bar File Explorer) ===
  {
    'nvim-neo-tree/neo-tree.nvim',
    branch = 'v3.x',
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", -- Required for icons
      "MunifTanjim/nui.nvim",
    },
    config = function()
      require('neo-tree').setup({
        window = {
          position = "left", -- Opens on the left side
          width = 30,
        },
        filesystem = {
          follow_current_file = { enabled = true },
        },
      })

      -- Keymaps to open/close Neo-tree (e.g., Control + N)
      vim.keymap.set('n', '<C-n>', ':Neotree toggle<CR>', { desc = 'Toggle Neo-tree' })
    end
  },

  -- === LSP/Language Intelligence ===
  -- A starter kit for LSP configuration
  {
      'VonHeikemen/lsp-zero.nvim',
      branch = 'v3.x',
      dependencies = {
          -- LSP Support
          {'neovim/nvim-lspconfig'},             -- Required for configuring language servers
          {'williamboman/mason.nvim'},           -- Required for installing language servers
          {'williamboman/mason-lspconfig.nvim'}, -- Required for integrating mason and lspconfig

          -- Autocompletion
          {'hrsh7th/nvim-cmp'},                  -- Required for completion engine
          {'hrsh7th/cmp-nvim-lsp'},              -- Required for LSP source
          {'L3MON4D3/LuaSnip'},                  -- Required for snippets
	  {'saadparwaiz1/cmp_luasnip'}
      },
      config = function()
        -- The configuration block for LSP Zero. This is enough to get basic features working.
        local lsp_zero = require('lsp-zero')
        
-- === Autocomplete (nvim-cmp + LuaSnip) ===
local cmp = require('cmp')
local luasnip = require('luasnip')

-- Load friendly snippets (optional but recommended)
require('luasnip.loaders.from_vscode').lazy_load()

cmp.setup({
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  
  mapping = cmp.mapping.preset.insert({
    -- Navigate completion menu
    ['<Tab>'] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { 'i', 's' }),

    ['<S-Tab>'] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { 'i', 's' }),

    -- Confirm selection
    ['<CR>'] = cmp.mapping.confirm({ select = true }),

    -- Manual trigger
    ['<C-Space>'] = cmp.mapping.complete(),
  }),

  sources = {
    { name = 'nvim_lsp' },
    { name = 'luasnip' },
    { name = 'buffer' },
    { name = 'path' },
  },
})
        -- 1. Setup Mason (the language server installer)
        require('mason').setup({})
        
        -- 2. Ensure servers are automatically installed and configured
        require('mason-lspconfig').setup({
          -- Ensure these servers are installed automatically
          ensure_installed = {
            'lua_ls',     -- For Lua and Neovim config files
            'jsonls',     -- For JSON filesary/Caches/com.apple.siri.embeddedspeech: is a directory 
            'html',       -- For HTML files
            'cssls',      -- For CSS files
            'ts_ls',   -- TypeScript/JavaScript support 
            'pyright',    -- Python language server
            'clangd',     -- C/C++ support
            -- 'jdtls',      -- Java support is complex and requires custom configuration. Commented out for now.
          },
          -- Automatically set up the servers once installed
          automatic_installation = true,
          -- Removed the generic handler function in favor of lsp_zero.setup_servers() below
        })
        
        -- CRITICAL FIX: Use the dedicated lsp-zero function to set up the installed servers.
        -- This ensures that Mason correctly registers 'tsserver' and others with nvim-lspconfig.
        lsp_zero.setup_servers()


        -- 3. Configure how diagnostics (errors/warnings) are displayed
        -- CRITICAL: Ensure underline is set to true to show the wavy line under the faulty code
        vim.diagnostic.config({
            virtual_text = true, -- Turn off floating error text (optional)
            signs = true,         -- Show error/warning symbols in the left column (like the 'W' you see)
            underline = true,     -- Underline the faulty code (This should make it visible!)
            update_in_insert = false, -- Don't constantly update while typing
		float = {
			focusable = false,
			style = "minimal",
			border = "rounded",
			source = "always",
			header = "",
			prefix = "",
		    },
        })
	

        -- 4. Setup basic keymaps for LSP
        lsp_zero.on_attach(function(client, bufnr)
          -- Keymap to quickly jump to the next error/diagnostic
          vim.keymap.set('n', ']d', function() vim.diagnostic.goto_next() end, { buffer = bufnr, desc = 'Next Diagnostic' })
          -- Keymap to quickly jump to the previous error/diagnostic
          vim.keymap.set('n', '[d', function() vim.diagnostic.goto_prev() end, { buffer = bufnr, desc = 'Prev Diagnostic' })
          
          -- Hover is now called immediately for faster response
          vim.keymap.set('n', 'K', function() vim.diagnostic.open_float(nil, {focus = false}) end, { buffer = bufnr, desc = 'Show diagnostic under cursor' })

          -- NEW: Show function signature help when cursor is inside parameters
          vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, { buffer = bufnr, desc = 'LSP Signature Help' })

          -- Apply default LSP Zero keymaps (Go-to-def, rename, code actions)
          lsp_zero.default_keymaps({buffer = bufnr})
        end)
      end
  }
},
{
    'nvim-telescope/telescope.nvim',
    tag = '0.1.x', -- Use a stable tag
    dependencies = { 
        'nvim-lua/plenary.nvim' -- Required utility library for async tasks
    },
    config = function()
      local builtin = require('telescope.builtin')
      -- Keymaps: <leader> + f + [key]
      vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = '[F]ind [F]iles' })
      vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = '[F]ind [G]rep (text search)' })
      vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = '[F]ind [B]uffers' })
      vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = '[F]ind [H]elp' })
    end
  })
