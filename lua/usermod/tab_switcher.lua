local M = {}

-- タブ一覧を取得して、選択したタブに移動
function M.switch_tab()
  -- すべてのタブページを取得
  local tabs = vim.api.nvim_list_tabpages()

  -- タブ番号とウィンドウ名をペアにしたリストを作成
  local tab_list = {}
  for _, tab in ipairs(tabs) do
    local tabnr = vim.api.nvim_tabpage_get_number(tab)
    local win = vim.api.nvim_tabpage_get_win(tab)
    local buf = vim.api.nvim_win_get_buf(win)
    local raw = vim.api.nvim_buf_get_name(buf)
    local buf_name = raw ~= '' and (vim.fn.fnamemodify(raw, ':h:t') .. '/' .. vim.fn.fnamemodify(raw, ':t')) or '[No Name]'
    local display_name = string.format('Tab %d: %s', tabnr, buf_name)
    table.insert(tab_list, { tabnr = tabnr, label = display_name })
  end
  require('fzf-lua').fzf_exec(
    vim.tbl_map(function(item) return item.label end, tab_list), 
    {
      prompt = 'Select Tab> ',
      actions = {
        ['default'] = function(selected)
          for _, item in ipairs(tab_list) do
            if item.label == selected[1] then
              vim.cmd('tabn ' .. item.tabnr)
              break
            end
          end
        end
      }
    }
  )
end

-- タブ一覧をユニーク化する（同じファイルを開いている重複タブを閉じる）
-- 閉じる前に、そのタブ内に未保存の変更があればセーブしてから閉じる（最低限の整合性）。
-- 名前無し／特殊バッファに未保存変更がある場合はセーブできないため、そのタブは残す。
function M.unique_tabs()
  local seen = {}
  local to_close = {}

  -- タブは主ウィンドウのバッファ名（フルパス）で識別する
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    local win = vim.api.nvim_tabpage_get_win(tab)
    local buf = vim.api.nvim_win_get_buf(win)
    local name = vim.api.nvim_buf_get_name(buf)
    if name ~= '' then
      if seen[name] then
        table.insert(to_close, tab)
      else
        seen[name] = true
      end
    end
    -- name == '' ([No Name]) は中身が別物の可能性があるので重複扱いしない
  end

  if #to_close == 0 then
    vim.notify('No duplicate tabs', vim.log.levels.INFO)
    return
  end

  local closed = 0
  local kept = 0
  for _, tab in ipairs(to_close) do
    if vim.api.nvim_tabpage_is_valid(tab) then
      -- このタブ内の未保存バッファをセーブ（保存できないものがあればタブを残す）
      local savable = true
      for _, w in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
        local b = vim.api.nvim_win_get_buf(w)
        if vim.bo[b].modified then
          local bname = vim.api.nvim_buf_get_name(b)
          if bname ~= '' and vim.bo[b].buftype == '' then
            local ok = pcall(function()
              vim.api.nvim_buf_call(b, function() vim.cmd('write') end)
            end)
            if not ok then savable = false end
          else
            -- 名前無し／特殊バッファは安全にセーブできない
            savable = false
          end
        end
      end

      if savable then
        vim.api.nvim_set_current_tabpage(tab)
        vim.cmd('tabclose')
        closed = closed + 1
      else
        kept = kept + 1
      end
    end
  end

  local msg = string.format('Unique tabs: closed %d duplicate(s)', closed)
  if kept > 0 then
    msg = msg .. string.format(', kept %d with unsavable changes', kept)
  end
  vim.notify(msg, vim.log.levels.INFO)
end

-- light プロファイル用のタブ操作一式（キーマップ / コマンド）を登録する。
-- full プロファイルは plugins/tabby.lua が同じ操作を独自に登録しているため、
-- setup() は light からのみ呼び、二重登録を避ける。
function M.setup()
  -- 新規タブ。tabnew 中に走る autocmd（rooter / nvim-tree など）で cwd が
  -- 変わっても、作成前の cwd に戻す。
  _G.tabcreate = function()
    local cwd = vim.fn.getcwd()
    vim.cmd('tabnew')
    vim.schedule(function()
      vim.api.nvim_set_current_dir(cwd)
    end)
  end

  _G.duplicate_current_window_in_new_tab = function()
    local current_buf = vim.api.nvim_get_current_buf()
    vim.cmd('tabnew')
    vim.api.nvim_set_current_buf(current_buf)
  end

  local function map(lhs, rhs, desc)
    vim.keymap.set('n', lhs, rhs, { noremap = true, silent = true, desc = desc })
  end

  -- <leader>t 系（full プロファイルの plugins/tabby.lua と同じ操作）
  map('<leader>ta', function() _G.tabcreate() end, 'New Tab')
  map('<leader>te', ':tabedit ', 'Edit Tab')
  map('<leader>tc', ':tabclose<CR>', 'Close Tab')
  map('<leader>tn', ':tabnext<CR>', 'Next Tab')
  map('<leader>tp', ':tabprevious<CR>', 'Previous Tab')
  map('<leader>tmp', ':-tabmove<CR>', 'Move Tab Left')
  map('<leader>tmn', ':+tabmove<CR>', 'Move Tab Right')
  map('<leader>tw', '<C-W>T', 'Move Window to New Tab')
  map('<leader>td', function() _G.duplicate_current_window_in_new_tab() end, 'Duplicate Window in New Tab')
  map('<leader>tl', function() M.switch_tab() end, 'Switch Tab')
  map('<leader>tu', function() M.unique_tabs() end, 'Unique Tabs')

  -- full プロファイルと同じ裸キーも使えるようにする
  map('ta', function() _G.tabcreate() end, 'New Tab')
  map('te', ':tabedit ', 'Edit Tab')
  map('tc', ':tabclose<CR>', 'Close Tab')
  map('tn', ':tabnext<CR>', 'Next Tab')
  map('tp', ':tabprevious<CR>', 'Previous Tab')
  map('tmp', ':-tabmove<CR>', 'Move Tab Left')
  map('tmn', ':+tabmove<CR>', 'Move Tab Right')
  map('tw', '<C-W>T', 'Move Window to New Tab')
  map('td', function() _G.duplicate_current_window_in_new_tab() end, 'Duplicate Window in New Tab')
  map('tl', function() M.switch_tab() end, 'Switch Tab')
  map('tu', function() M.unique_tabs() end, 'Unique Tabs')

  if vim.fn.exists(':TabUnique') == 0 then
    vim.api.nvim_create_user_command('TabUnique', function()
      M.unique_tabs()
    end, { desc = 'Close duplicate tabs (save modified buffers first)' })
  end

  -- which-key があれば <leader>t をグループとして表示する。
  local ok, wk = pcall(require, 'which-key')
  if ok then
    wk.add({ { '<leader>t', group = 'Tabs/Windows' } })
  end
end

return M
