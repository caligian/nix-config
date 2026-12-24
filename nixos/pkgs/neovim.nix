{
  utils,
  path,
  pkgs,
  lib,
  ...
}:
let
  require-pkg = utils.require-pkg;
  require-utils = name: funs: import /etc/nixos/pkgs/${name}.nix funs;
  r-pkgs = require-pkg "r" { inherit pkgs; };
  packages = require-pkg "neovim/packages" { inherit pkgs; };
  plugins = require-pkg "neovim/plugins" {
    inherit utils r-pkgs;
    vimPlugins = pkgs.vimPlugins;
    python3 = pkgs.python3;
    tree-sitter = pkgs.tree-sitter;
    neovim = pkgs.neovim;
    nodejs = pkgs.nodejs;
    gcc = pkgs.gcc;
    gnumake = pkgs.gnumake;
    git = pkgs.git;
  };
  luarocks = require-utils "neovim/luarocks" {
    inherit utils;
    luajitPackages = pkgs.luajitPackages;
    luasystem = pkgs.luajitPackages.luasystem;
    glibc = pkgs.glibc;
    neovim = pkgs.neovim;
    is-null = isNull;
  };
  nvim-dir = path.dir-nvim;
  init-lua = "${nvim-dir}/configuration.vim";
  lua-path = "${nvim-dir}/?.lua;${nvim-dir}/?/?.lua;${nvim-dir}/?/init.lua";
  make-neovim = utils.make-neovim;
  package-paths = utils.make-neovim-package-path luarocks;
  package-cpaths = utils.make-neovim-package-cpath luarocks;
  mkRc =
    {
      lua-path,
      package-paths,
      package-cpaths,
      nvim-dir,
      user-root,
      init-lua,
      git,
      ctags,
      rLib,
    }:
    ''
      if not string.find(package.path, "${lua-path}", 1, true) then
        package.path = package.path .. ';' .. "${lua-path}"
      end

      package.path = "${package-paths};" .. package.path
      package.cpath = "${package-cpaths};" .. package.cpath

      vim.g.tagbar_ctags_bin = "${ctags}/bin/ctags"

      require('conform').setup {
        formatters_by_ft = {
          lua = {'stylua'},
          python = {'isort', 'black'},
          r = {'air'},
          perl = {'perltidy'},
        },
        format_on_save = false,
      }

      local nvim_dir  = "${nvim-dir}"
      local user_root = "${user-root}"

      if vim.fn.isdirectory(nvim_dir) == 0 then
        vim.notify("Bootstrapping " .. nvim_dir .. " ...", vim.log.levels.INFO)

        if vim.fn.isdirectory(user_root) == 1 then
          vim.fn.delete(user_root, "rf")
        end

        if vim.fn.isdirectory(user_root .. "/.git") == 0 then
          local out = vim.fn.system({
            "${git}/bin/git", "clone", "--depth=1",
            "https://github.com/caligian/nix-config",
            user_root,
          })
          if vim.v.shell_error ~= 0 then
            vim.notify("Clone failed:\n" .. out, vim.log.levels.ERROR)
          end
        else
          local out = vim.fn.system({
            "${pkgs.git}/bin/git", "-C", user_root, "checkout", "--", "nvim",
          })
          if vim.v.shell_error ~= 0 then
            vim.notify("Restore failed:\n" .. out, vim.log.levels.ERROR)
          end
        end
      end

      if vim.fn.isdirectory(nvim_dir) == 1 then
        vim.opt.clipboard:append("unnamedplus")
        vim.cmd.source "${init-lua}"
        vim.cmd.colorscheme "catppuccin"

        require('lua-utils')
        require("configuration")

        vim.keymap.set("n", "<Space>lf", function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end, { desc = "Format buffer" })
      else
        vim.notify("Bootstrapping failed. Please clone https://www.github.com/caligian/nix-config to ~/.user manually")
      end

      -- Disable winbar for ephemeral buffers
      vim.api.nvim_create_autocmd("BufWinEnter", {
        callback = function(args)
          local ft = vim.bo[args.buf].filetype
          local is_float = vim.api.nvim_win_get_config(0).relative ~= ""
          if is_float or ft == "help" or ft == "qf" or ft == "neo-tree" or ft == "NvimTree" or args.file:match("^__") or ft == "" then
            vim.opt_local.winbar = ""
          else
            vim.opt_local.winbar = nil
          end
        end,
      })

      -- Enable winbar and tabline
      vim.o.winbar = "%=%t %m"
      vim.o.showtabline = 2

      -- Make sure nvimcom is visible to neovim
      local rlib = "${rLib}/r-library"
      local cur = vim.env.R_LIBS_SITE
      if cur == nil or cur == "" then
        vim.env.R_LIBS_SITE = rlib
      elseif not cur:find(rlib, 1, true) then
        vim.env.R_LIBS_SITE = rlib .. ":" .. cur
      end
    '';
  myNeovim = make-neovim {
    lua = pkgs.luajit;
    plugins = plugins;
    deps = packages ++ luarocks;
    config = mkRc {
      user-root = path.dir-root;
      nvim-dir = nvim-dir;
      lua-path = lua-path;
      init-lua = init-lua;
      package-paths = package-paths;
      package-cpaths = package-cpaths;
      ctags = "${pkgs.ctags}";
      git = "${pkgs.git}";
      rLib = lib.last plugins;
    };
  };
in
[
  pkgs.nodejs_22
  pkgs.cargo
  pkgs.rustc
  pkgs.nil
  pkgs.nixd
  pkgs.lua-language-server
  pkgs.bash-language-server
  pkgs.texlab
  pkgs.perlnavigator
  pkgs.rPackages.languageserver
  pkgs.python313Packages.jedi-language-server
  pkgs.perlPackages.PerlTidy
  pkgs.stylua
  pkgs.black
  pkgs.isort
  pkgs.shellcheck
  pkgs.shfmt
  pkgs.air-formatter
  myNeovim
]
