return {
  'xTacobaco/cursor-agent.nvim',

  config = function()
    local agent = require 'cursor-agent'

    local function current_file_path(bufnr)
      local path = vim.api.nvim_buf_get_name(bufnr or 0)
      if path == '' then
        return nil
      end
      return vim.fn.fnamemodify(path, ':.')
    end

    -- Get visual selection from a buffer (uses that buffer's '< and '> marks).
    local function get_visual_selection_from_buf(bufnr)
      local start_pos = vim.api.nvim_buf_get_mark(bufnr, '<')
      local end_pos = vim.api.nvim_buf_get_mark(bufnr, '>')
      if not start_pos or not end_pos then
        return ''
      end
      local start_row, start_col = start_pos[1], start_pos[2]
      local end_row, end_col = end_pos[1], end_pos[2]
      local r1 = math.min(start_row, end_row)
      local r2 = math.max(start_row, end_row)
      local c1 = math.min(start_col, end_col)
      local c2 = math.max(start_col, end_col)
      if vim.opt.selection:get() == 'exclusive' and c2 > 0 then
        c2 = c2 - 1
      end
      local lines = vim.api.nvim_buf_get_lines(bufnr, r1 - 1, r2, false)
      if not lines or #lines == 0 then
        return ''
      end
      local c1_1, c2_1 = c1 + 1, c2 + 1
      if r1 == r2 then
        lines[1] = string.sub(lines[1], c1_1, c2_1)
      else
        lines[1] = string.sub(lines[1], c1_1)
        lines[#lines] = string.sub(lines[#lines], 1, c2_1)
      end
      return table.concat(lines, '\n')
    end

    local function leave_visual_mode()
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'x', false)
    end

    -- Open agent with prompt. For very long text we use a temp file to avoid ARG_MAX.
    local MAX_PROMPT_ARG = 32000
    local function open_agent_with(text)
      if not text or text == '' then
        agent.ask {}
        return
      end
      if #text <= MAX_PROMPT_ARG then
        agent.ask { prompt = text }
        return
      end
      local util = require 'cursor-agent.util'
      local tmp = util.write_tempfile(text, '.txt')
      agent.ask { file = tmp, title = 'Cursor Agent' }
    end

    local function ask_about_file(bufnr)
      local file = current_file_path(bufnr)
      if not file then
        vim.notify('Buffer has no file path', vim.log.levels.WARN, { title = 'cursor-agent' })
        return
      end
      open_agent_with('@' .. file .. ' ')
    end

    -- toggle agent
    vim.keymap.set('n', '<leader>a', ':CursorAgent<CR>', { desc = 'Cursor Agent: Toggle' })

    vim.keymap.set('v', '<leader>a', function()
      local bufnr = vim.api.nvim_get_current_buf()
      local sel = get_visual_selection_from_buf(bufnr)
      leave_visual_mode()
      vim.schedule(function()
        if sel == '' then
          vim.notify('No selection', vim.log.levels.WARN, { title = 'cursor-agent' })
          return
        end
        open_agent_with(sel)
      end)
    end, { desc = 'Cursor Agent: Ask selection' })

    vim.keymap.set({ 'n', 'v' }, '<leader>A', function()
      local bufnr = vim.api.nvim_get_current_buf()
      leave_visual_mode()
      vim.schedule(function()
        ask_about_file(bufnr)
      end)
    end, { desc = 'Cursor Agent: Ask about file (path)' })

    vim.keymap.set('v', '<leader>e', function()
      local bufnr = vim.api.nvim_get_current_buf()
      local sel = get_visual_selection_from_buf(bufnr)
      leave_visual_mode()
      vim.schedule(function()
        if sel == '' then
          vim.notify('No selection', vim.log.levels.WARN, { title = 'cursor-agent' })
          return
        end
        open_agent_with(sel .. '\n\nwhat does this do?')
      end)
    end, { desc = 'Cursor Agent: What does this do?' })

    vim.keymap.set('v', '<leader>r', function()
      local bufnr = vim.api.nvim_get_current_buf()
      local sel = get_visual_selection_from_buf(bufnr)
      leave_visual_mode()
      vim.schedule(function()
        if sel == '' then
          vim.notify('No selection', vim.log.levels.WARN, { title = 'cursor-agent' })
          return
        end
        open_agent_with(
          sel .. '\n\nreview this code, flag any concerns and suggest any improvements, do not make any changes'
        )
      end)
    end, { desc = 'Cursor Agent: review this code' })
  end,
}
