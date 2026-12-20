return {
  'mrjones2014/smart-splits.nvim',
  config = function()
    local smart_splits = require 'smart-splits'

    -- recommended mappings
    -- resizing splits
    -- these keymaps will also accept a range,
    -- for example `10<C-S-h>` will `resize_left` by `(10 * config.default_amount)`
    vim.keymap.set('n', '<C-S-h>', smart_splits.resize_left)
    vim.keymap.set('n', '<C-S-j>', smart_splits.resize_down)
    vim.keymap.set('n', '<C-S-k>', smart_splits.resize_up)
    vim.keymap.set('n', '<C-S-l>', smart_splits.resize_right)
    -- moving between splits
    vim.keymap.set('n', '<C-h>', smart_splits.move_cursor_left)
    vim.keymap.set('n', '<C-j>', smart_splits.move_cursor_down)
    vim.keymap.set('n', '<C-k>', smart_splits.move_cursor_up)
    vim.keymap.set('n', '<C-l>', smart_splits.move_cursor_right)
    vim.keymap.set('n', '<C-\\>', smart_splits.move_cursor_previous)
    -- swapping buffers between windows
    vim.keymap.set('n', '<leader><leader>h', smart_splits.swap_buf_left)
    vim.keymap.set('n', '<leader><leader>j', smart_splits.swap_buf_down)
    vim.keymap.set('n', '<leader><leader>k', smart_splits.swap_buf_up)
    vim.keymap.set('n', '<leader><leader>l', smart_splits.swap_buf_right)

    -- Warp panes: ~/.config/skhd/warp-nav.sh calls this on ctrl+hjkl,
    -- and with mod = 'shift' on ctrl+shift+hjkl to resize.
    -- Returns 1 when there is no split to act on, so Warp should act instead.
    local opposite = { h = 'l', j = 'k', k = 'j', l = 'h' }
    function _G.WarpNav(dir, mod)
      local resize = mod == 'shift'
      local win = vim.fn.winnr()
      -- A split on either side can be resized, but only one that way can be moved to
      local no_split = win == vim.fn.winnr(dir) and (not resize or win == vim.fn.winnr(opposite[dir]))
      local is_float = vim.api.nvim_win_get_config(0).relative ~= ''
      if vim.api.nvim_get_mode().mode == 'n' and not is_float and no_split then
        return 1
      end
      vim.api.nvim_feedkeys(vim.keycode((resize and '<C-S-' or '<C-') .. dir .. '>'), 'mt', false)
      return 0
    end

    if vim.env.TERM_PROGRAM == 'WarpTerminal' and #vim.api.nvim_list_uis() > 0 then
      -- Tells warp-nav.sh which Neovim, if any, has focus
      local focus_file = vim.fn.stdpath 'cache' .. '/warp-focus'
      local group = vim.api.nvim_create_augroup('warp-nav', { clear = true })
      local function gained()
        vim.fn.writefile({ vim.v.servername }, focus_file)
      end
      local function lost()
        -- Another Neovim may already have claimed focus
        if vim.fn.filereadable(focus_file) == 1 and vim.fn.readfile(focus_file)[1] == vim.v.servername then
          vim.fn.delete(focus_file)
        end
      end
      vim.api.nvim_create_autocmd({ 'FocusGained', 'VimResume' }, { group = group, callback = gained })
      vim.api.nvim_create_autocmd({ 'FocusLost', 'VimSuspend', 'VimLeavePre' }, { group = group, callback = lost })
      gained()
    end
  end,
}
