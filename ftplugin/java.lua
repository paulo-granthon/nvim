local jdtls_ok, jdtls = pcall(require, 'jdtls')
if not jdtls_ok then return end

local home = os.getenv('HOME')
local mason_jdtls = home .. '/.local/share/nvim/mason/packages/jdtls'

local root_dir = require('jdtls.setup').find_root({ 'gradlew', 'mvnw', '.git' })
if not root_dir then return end

-- Per-project data dir, keyed by the project's root folder name.
local workspace = home .. '/.local/share/eclipse/' .. vim.fn.fnamemodify(root_dir, ':p:h:t')

-- jdtls itself must run on Java 17+, even for projects targeting older versions.
local launcher = vim.fn.glob(mason_jdtls .. '/plugins/org.eclipse.equinox.launcher_*.jar')

-- Detect available project runtimes (only advertise the ones that exist on disk).
local runtimes = {}
for _, rt in ipairs({
  { name = 'JavaSE-11', path = '/usr/lib/jvm/java-11-openjdk' },
  { name = 'JavaSE-17', path = '/usr/lib/jvm/java-17-openjdk' },
  { name = 'JavaSE-21', path = '/usr/lib/jvm/java-21-openjdk' },
}) do
  if vim.uv.fs_stat(rt.path) then table.insert(runtimes, rt) end
end

local config = {
  cmd = {
    '/usr/lib/jvm/java-17-openjdk/bin/java',
    '-Declipse.application=org.eclipse.jdt.ls.core.id1',
    '-Dosgi.bundles.defaultStartLevel=4',
    '-Declipse.product=org.eclipse.jdt.ls.core.product',
    '-Dlog.protocol=true',
    '-Dlog.level=ALL',
    '-Xmx4g',
    '--add-modules=ALL-SYSTEM',
    '--add-opens', 'java.base/java.util=ALL-UNNAMED',
    '--add-opens', 'java.base/java.lang=ALL-UNNAMED',
    '-javaagent:' .. mason_jdtls .. '/lombok.jar',
    '-jar', launcher,
    '-configuration', mason_jdtls .. '/config_linux',
    '-data', workspace,
  },
  root_dir = root_dir,
  settings = {
    java = {
      signatureHelp = { enabled = true },
      contentProvider = { preferred = 'fernflower' },
      completion = {
        favoriteStaticMembers = {
          'org.hamcrest.MatcherAssert.assertThat',
          'org.hamcrest.Matchers.*',
          'org.hamcrest.CoreMatchers.*',
          'org.junit.jupiter.api.Assertions.*',
          'java.util.Objects.requireNonNull',
          'java.util.Objects.requireNonNullElse',
          'org.mockito.Mockito.*',
        },
        filteredTypes = { 'com.sun.*', 'io.micrometer.shaded.*', 'java.awt.*', 'jdk.*', 'sun.*' },
      },
      sources = {
        organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 },
      },
      codeGeneration = {
        toString = {
          template = '${object.className}{${member.name()}=${member.value}, ${otherMembers}}',
        },
        hashCodeEquals = { useJava7Objects = true },
        useBlocks = true,
      },
      configuration = { runtimes = runtimes },
    },
  },
  -- Shared keymaps come from the LspAttach autocmd in lua/lsp/init.lua; only the
  -- jdtls-specific extensions are wired here.
  on_attach = function(_, bufnr)
    local opts = { buffer = bufnr, noremap = true, silent = true }
    vim.keymap.set('n', '<C-o>', jdtls.organize_imports, opts)
    vim.keymap.set('n', '<space>ev', jdtls.extract_variable, opts)
    vim.keymap.set('n', '<space>ec', jdtls.extract_constant, opts)
    vim.keymap.set('v', '<space>em', function() jdtls.extract_method(true) end, opts)
  end,
}

jdtls.start_or_attach(config)
