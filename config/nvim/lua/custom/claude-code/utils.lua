local M = {}

-- Get current file path relative to working directory
function M.get_file_path()
  return vim.fn.expand '%:p'
end

-- Get current line number
function M.get_line_number()
  return vim.fn.line '.'
end

-- Get column number
function M.get_column_number()
  return vim.fn.col '.'
end

-- Get current buffer content
function M.get_buffer_content()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  return table.concat(lines, '\n')
end

-- Get diagnostics for current file
function M.get_diagnostics()
  local diagnostics = vim.diagnostic.get(0)
  if vim.tbl_isempty(diagnostics) then
    return nil
  end

  local formatted = {}
  for _, diag in ipairs(diagnostics) do
    table.insert(formatted, {
      line = diag.lnum + 1,
      col = diag.col + 1,
      severity = vim.diagnostic.severity[diag.severity],
      message = diag.message,
      source = diag.source or 'unknown',
    })
  end
  return formatted
end

-- Get selected text
function M.get_selected_text()
  local start_line = vim.fn.getpos("'<")[2]
  local start_col = vim.fn.getpos("'<")[3]
  local end_line = vim.fn.getpos("'>")[2]
  local end_col = vim.fn.getpos("'>")[3]

  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

  if #lines == 0 then
    return nil
  end

  if #lines == 1 then
    return lines[1]:sub(start_col, end_col)
  end

  -- Adjust first and last lines
  lines[1] = lines[1]:sub(start_col)
  lines[#lines] = lines[#lines]:sub(1, end_col)

  return table.concat(lines, '\n')
end

-- Get context around current cursor
function M.get_context_lines(before, after)
  before = before or 5
  after = after or 5

  local current_line = M.get_line_number()
  local start_line = math.max(1, current_line - before)
  local end_line = math.min(vim.api.nvim_buf_line_count(0), current_line + after)

  local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
  return {
    content = table.concat(lines, '\n'),
    start_line = start_line,
    end_line = end_line,
  }
end

-- Escape string for shell
function M.escape_shell(str)
  return "'" .. str:gsub("'", "'\\''") .. "'"
end

-- Execute Claude command
function M.execute_claude(prompt, options)
  options = options or {}

  local cmd = { 'claude', '-p' }

  -- Add output format flag
  if options.json then
    table.insert(cmd, '--output-format')
    table.insert(cmd, 'json')
  end

  -- Add allowed tools
  if options.allowed_tools then
    table.insert(cmd, '--allowedTools')
    table.insert(cmd, options.allowed_tools)
  end

  -- Add system prompt
  if options.append_system_prompt then
    table.insert(cmd, '--append-system-prompt')
    table.insert(cmd, M.escape_shell(options.append_system_prompt))
  end

  -- Execute and capture output, passing prompt via stdin
  local output = vim.fn.system(table.concat(cmd, ' '), prompt)

  if vim.v.shell_error ~= 0 then
    return nil, 'Claude Code error: ' .. output
  end

  return output
end

-- Format output in a window
function M.display_output(output, title)
  -- Create a new floating window or split
  local width = math.floor(vim.o.columns * 0.9)
  local height = math.floor(vim.o.lines * 0.8)

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(output, '\n'))
  vim.api.nvim_buf_set_option(buf, 'modifiable', false)
  vim.api.nvim_buf_set_option(buf, 'buftype', 'nofile')
  vim.api.nvim_buf_set_option(buf, 'filetype', 'markdown')

  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    col = (vim.o.columns - width) / 2,
    row = (vim.o.lines - height) / 2,
    border = 'rounded',
    title = title or 'Claude Code Response',
  })

  -- Store the original buffer to refresh after closing
  local original_buf = vim.fn.bufnr '#'

  -- Allow closing with q or Esc and refresh original buffer
  local close_and_refresh = function()
    vim.api.nvim_win_close(win, true)
    -- Refresh the original buffer
    if vim.api.nvim_buf_is_valid(original_buf) then
      vim.api.nvim_buf_call(original_buf, function()
        vim.cmd 'checktime'
        vim.cmd 'edit'
      end)
    end
  end

  vim.api.nvim_buf_set_keymap(buf, 'n', 'q', '', { noremap = true, silent = true, callback = close_and_refresh })
  vim.api.nvim_buf_set_keymap(buf, 'n', '<Esc>', '', { noremap = true, silent = true, callback = close_and_refresh })
end

-- Create a progress window
function M.create_progress_window(title)
  local width = math.floor(vim.o.columns * 0.9)
  local height = math.floor(vim.o.lines * 0.8)

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_option(buf, 'buftype', 'nofile')
  vim.api.nvim_buf_set_option(buf, 'filetype', 'markdown')

  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    col = (vim.o.columns - width) / 2,
    row = (vim.o.lines - height) / 2,
    border = 'rounded',
    title = title or 'Claude Code - Working...',
  })

  return buf, win
end

-- Update progress window content
function M.update_progress_window(buf, lines)
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_set_option(buf, 'modifiable', true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.api.nvim_buf_set_option(buf, 'modifiable', false)
  end
end

return M
