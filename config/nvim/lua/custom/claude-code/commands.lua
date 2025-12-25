local M = {}
local utils = require 'custom.claude-code.utils'

-- Basic Claude question
function M.ask_claude(query)
  if not query or query == '' then
    vim.ui.input({ prompt = 'Ask Claude: ' }, function(input)
      if input and input ~= '' then
        M.ask_claude(input)
      end
    end)
    return
  end

  local output, err = utils.execute_claude(query, {
    allowed_tools = 'Read,Edit,Bash',
  })

  if err then
    vim.notify(err, vim.log.levels.ERROR)
    return
  end

  utils.display_output(output, 'Claude: ' .. query)
end

-- Ask Claude with file and line context
function M.ask_claude_with_context(query)
  if not query or query == '' then
    vim.ui.input({ prompt = 'Ask Claude (with context): ' }, function(input)
      if input and input ~= '' then
        M.ask_claude_with_context(input)
      end
    end)
    return
  end

  local file_path = utils.get_file_path()
  local line_num = utils.get_line_number()
  local context = utils.get_context_lines(10, 5)
  local diagnostics = utils.get_diagnostics()

  -- Build the prompt with context
  local prompt_parts = {
    query,
    '',
    'File: ' .. file_path,
    'Current line: ' .. line_num,
    'Column: ' .. utils.get_column_number(),
    '',
    'Context (lines ' .. context.start_line .. '-' .. context.end_line .. '):',
    '```',
    context.content,
    '```',
  }

  -- Add diagnostics if any
  if diagnostics then
    table.insert(prompt_parts, '')
    table.insert(prompt_parts, 'Diagnostics at this location:')
    for _, diag in ipairs(diagnostics) do
      table.insert(
        prompt_parts,
        string.format('  Line %d, Col %d [%s] %s (%s)', diag.line, diag.col, diag.severity, diag.message, diag.source)
      )
    end
  end

  local full_prompt = table.concat(prompt_parts, '\n')

  -- Create progress window immediately
  local progress_lines = {
    '# Claude is working on your question...',
    '',
    '## Your Question:',
    query,
    '',
    '## Context:',
    'File: ' .. file_path,
    'Line: ' .. line_num,
    '',
    '⏳ Waiting for Claude response...',
  }

  local buf, win = utils.create_progress_window('Claude at ' .. file_path .. ':' .. line_num)
  utils.update_progress_window(buf, progress_lines)

  -- Execute Claude in background
  vim.schedule(function()
    local output, err = utils.execute_claude(full_prompt, {
      allowed_tools = 'Read,Edit,Bash',
    })

    if err then
      utils.update_progress_window(buf, { '# Error', '', err })
      return
    end

    utils.update_progress_window(buf, vim.split(output, '\n'))

    local original_buf = vim.fn.bufnr '#'
    local close_and_refresh = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
      if vim.api.nvim_buf_is_valid(original_buf) then
        vim.api.nvim_buf_call(original_buf, function()
          vim.cmd 'checktime'
          vim.cmd 'edit'
        end)
      end
    end

    vim.api.nvim_buf_set_keymap(buf, 'n', 'q', '', { noremap = true, silent = true, callback = close_and_refresh })
    vim.api.nvim_buf_set_keymap(buf, 'n', '<Esc>', '', { noremap = true, silent = true, callback = close_and_refresh })
  end)
end

-- Fix diagnostics at cursor
function M.fix_diagnostics(query)
  local file_path = utils.get_file_path()
  local line_num = utils.get_line_number()
  local diagnostics = utils.get_diagnostics()

  if not diagnostics or #diagnostics == 0 then
    vim.notify('No diagnostics found at cursor', vim.log.levels.WARN)
    return
  end

  local context = utils.get_context_lines(5, 3)

  -- Build the fix prompt
  local prompt_parts = {
    (query and query ~= '') and query or 'Fix the lint warning/error on this line',
    '',
    'File: ' .. file_path,
    'Line: ' .. line_num,
    '',
    'Context:',
    '```',
    context.content,
    '```',
    '',
    'Issues to fix:',
  }

  for _, diag in ipairs(diagnostics) do
    if diag.line == line_num then
      table.insert(prompt_parts, string.format('  [%s] %s (%s)', diag.severity, diag.message, diag.source))
    end
  end

  table.insert(prompt_parts, '')
  table.insert(prompt_parts, 'Provide the fixed code and explain the changes.')

  local full_prompt = table.concat(prompt_parts, '\n')

  -- Create progress window immediately
  local progress_lines = {
    '# Claude is working on your request...',
    '',
    '## Context:',
    'File: ' .. file_path,
    'Line: ' .. line_num,
    '',
    '## Issues to fix:',
  }
  for _, diag in ipairs(diagnostics) do
    if diag.line == line_num then
      table.insert(progress_lines, string.format('- [%s] %s', diag.severity, diag.message))
    end
  end
  table.insert(progress_lines, '')
  table.insert(progress_lines, '⏳ Waiting for Claude response...')

  local buf, win = utils.create_progress_window('Claude: Fixing diagnostics at ' .. file_path .. ':' .. line_num)
  utils.update_progress_window(buf, progress_lines)

  -- Execute Claude in background
  vim.schedule(function()
    local output, err = utils.execute_claude(full_prompt, {
      allowed_tools = 'Read,Edit,Bash',
    })

    if err then
      utils.update_progress_window(buf, { '# Error', '', err })
      return
    end

    -- Update window with actual response
    utils.update_progress_window(buf, vim.split(output, '\n'))

    -- Add close and refresh keybindings
    local original_buf = vim.fn.bufnr '#'
    local close_and_refresh = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
      if vim.api.nvim_buf_is_valid(original_buf) then
        vim.api.nvim_buf_call(original_buf, function()
          vim.cmd 'checktime'
          vim.cmd 'edit'
        end)
      end
    end

    vim.api.nvim_buf_set_keymap(buf, 'n', 'q', '', { noremap = true, silent = true, callback = close_and_refresh })
    vim.api.nvim_buf_set_keymap(buf, 'n', '<Esc>', '', { noremap = true, silent = true, callback = close_and_refresh })
  end)
end

-- Ask about visually selected text
function M.ask_claude_visual(query)
  if not query or query == '' then
    vim.ui.input({ prompt = 'Ask Claude about selection: ' }, function(input)
      if input and input ~= '' then
        M.ask_claude_visual(input)
      end
    end)
    return
  end

  local selected_text = utils.get_selected_text()
  if not selected_text then
    vim.notify('No text selected', vim.log.levels.WARN)
    return
  end

  local file_path = utils.get_file_path()
  local start_line = vim.fn.getpos("'<")[2]

  local prompt_parts = {
    query,
    '',
    'File: ' .. file_path,
    'Starting at line: ' .. start_line,
    '',
    'Selected code:',
    '```',
    selected_text,
    '```',
  }

  local full_prompt = table.concat(prompt_parts, '\n')

  vim.notify('Asking Claude about selection...', vim.log.levels.INFO)

  local output, err = utils.execute_claude(full_prompt, {
    allowed_tools = 'Read,Edit,Bash',
  })

  if err then
    vim.notify(err, vim.log.levels.ERROR)
    return
  end

  utils.display_output(output, 'Claude: Selection from ' .. file_path)
end

return M
