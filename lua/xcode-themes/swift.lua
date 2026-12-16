local M = {}

-- sourcekit-lsp marks argument labels as plain functions, even for SDK calls. Xcode colors
-- them like the function they belong to, so `spacing:` in `VStack(spacing: 2)` is an SDK color.
function M.setup()
  vim.api.nvim_create_autocmd('LspTokenUpdate', {
    group = vim.api.nvim_create_augroup('xcode-themes-swift-labels', { clear = true }),
    callback = function(args)
      local token = args.data.token
      if not vim.startswith(vim.g.colors_name or '', 'xcode-') or token.type ~= 'function' or vim.bo[args.buf].filetype ~= 'swift' then
        return
      end
      local ok, node = pcall(vim.treesitter.get_node, { bufnr = args.buf, pos = { token.line, token.start_col } })
      if not ok or not node or not node:parent() or node:parent():type() ~= 'value_argument_label' then
        return
      end
      while node and node:type() ~= 'call_expression' do
        node = node:parent()
      end
      local callee = node and node:named_child(0)
      -- For `a.b.c(...)`, descend to `c`.
      while callee and callee:named_child_count() > 0 do
        callee = callee:named_child(callee:named_child_count() - 1)
      end
      if not callee then
        return
      end
      local row, col = callee:start()
      for _, t in ipairs(vim.lsp.semantic_tokens.get_at_pos(args.buf, row, col) or {}) do
        if t.modifiers.defaultLibrary and t.start_col == col then
          vim.lsp.semantic_tokens.highlight_token(token, args.buf, args.data.client_id, '@lsp.typemod.function.defaultLibrary.swift')
          return
        end
      end
    end,
  })
end

return M
