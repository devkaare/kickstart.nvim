return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
    lazy = false,

    config = function()
      require('nvim-treesitter').install {
        'bash',
        'c',
        'diff',
        'html',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'ruby',
      }

      -- Enable Treesitter highlighting
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)

          if lang then
            pcall(vim.treesitter.start, args.buf, lang)
          end
        end,
      })

      -- Enable indentation (except Ruby)
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          if args.match ~= 'ruby' then
            pcall(function()
              vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end)
          end
        end,
      })
    end,
  },
}
