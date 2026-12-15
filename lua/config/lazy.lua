local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  -- bootstrap lazy.nvim
  -- stylua: ignore
  vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(vim.env.LAZY or lazypath)

require("lazy").setup({
  spec = {
    -- add LazyVim and import its plugins
    { "LazyVim/LazyVim", import = "lazyvim.plugins" },
    -- import/override with your plugins
    { import = "plugins.core" },
    { import = "plugins.coding" },
    { import = "plugins.navigation" },
    { import = "plugins.lang" },
    { import = "plugins.util" },
    { import = "plugins.picker" },
    { import = "plugins.ui" },
  },
  defaults = {
    -- Lazy-load all plugins by default; each spec needs a trigger (event/keys/cmd/ft)
    -- or must be required by another plugin to load.
    lazy = true,
    -- It's recommended to leave version=false for now, since a lot the plugin that support versioning,
    -- have outdated releases, which may break your Neovim install.
    version = false, -- always use the latest git commit
    -- version = "*", -- try installing the latest stable version for plugins that support semver
  },
  install = { colorscheme = { "tokyonight" } },
  -- No automatic update checks: they `git fetch` every plugin in the
  -- background, which is noticeably slow on Windows. Check manually with `C`
  -- inside `:Lazy` instead.
  checker = { enabled = false },
  -- No plugin here needs luarocks; disabling it silences the checkhealth error.
  rocks = { enabled = false },
  performance = {
    rtp = {
      -- disable some rtp plugins
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
