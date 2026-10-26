{ pkgs, ... }:

{
  # LazyVim: the starter config lives here, lazy.nvim installs the plugins on
  # first launch. Mason's prebuilt language servers run thanks to nix-ld.
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    # LazyVim needs neither provider; adopt the new defaults
    withRuby = false;
    withPython3 = false;
    # Tools LazyVim expects on PATH (treesitter compiles parsers with gcc)
    extraPackages = with pkgs; [
      gcc
      gnumake
      git
      curl
      unzip
      nodejs
      python3
      lazygit
      fd
      ripgrep
      tree-sitter
      wl-clipboard
    ];
  };

  xdg.configFile."nvim/init.lua".text = ''
    require("config.lazy")
  '';

  xdg.configFile."nvim/lua/config/lazy.lua".text = ''
    local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
    if not (vim.uv or vim.loop).fs_stat(lazypath) then
      local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath })
      if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({ { "Failed to clone lazy.nvim:\n", "ErrorMsg" }, { out, "WarningMsg" } }, true, {})
        os.exit(1)
      end
    end
    vim.opt.rtp:prepend(lazypath)

    require("lazy").setup({
      spec = {
        { "LazyVim/LazyVim", import = "lazyvim.plugins" },
        { import = "plugins" },
      },
      defaults = { lazy = false, version = false },
      install = { colorscheme = { "tokyonight", "habamax" } },
      checker = { enabled = true, notify = false },
      performance = {
        rtp = {
          disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin" },
        },
      },
    })
  '';

  # Your own plugin specs go in lua/plugins/*.lua; lazy.nvim needs the dir to exist
  xdg.configFile."nvim/lua/plugins/user.lua".text = ''
    return {}
  '';

  # Opening a text file from Dolphin/the desktop: nvim in a kitty window
  xdg.desktopEntries.nvim-kitty = {
    name = "Neovim (kitty)";
    genericName = "Text Editor";
    exec = "kitty -e nvim %F";
    icon = "nvim";
    terminal = false;
    categories = [ "Utility" "TextEditor" ];
    mimeType = [ "text/plain" ];
  };
}
