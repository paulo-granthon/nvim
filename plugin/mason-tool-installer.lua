local mason_tool_installer_ok, mason_tool_installer_or_err = pcall(require, 'mason-tool-installer')
if not mason_tool_installer_ok then return print(mason_tool_installer_or_err .. '\n\n' .. debug.traceback()) end

local mason_tool_installer = mason_tool_installer_or_err

mason_tool_installer.setup({
  ensure_installed = {
    'eslint',
    'cpplint',
    'stylelint',
    'prettier',
    'hadolint',
    'jsonlint',
    'luacheck',
    'stylua',
    'markdownlint',
    'flake8',
    'shellcheck',
    'yamllint',
    'tree-sitter-cli', -- required by nvim-treesitter (main) to compile parsers
    -- language servers
    'gopls',
    'bash-language-server',
    'jdtls',
    'rust-analyzer',
    -- 'csharpier',
  },
})
