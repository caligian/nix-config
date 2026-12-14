{
  utils,
  path,
  pkgs,
  lib,
  ...
}:
let
  importpkg = utils.importpkg;
  importmodule = name: funs: import /etc/nixos/pkgs/${name}.nix funs;
  rPkgs = importpkg "r" {};
  packages = importmodule "neovim/packages" {
    inherit pkgs lib rPkgs;
    mkDerivation = utils.mkDerivation;
  };
  rnvim = lib.last packages;
  plugins = importmodule "neovim/plugins" {
    vimPlugins = pkgs.vimPlugins;
  };
  luarocks = importmodule "neovim/luarocks" {
    luajitPackages = pkgs.luajitPackages;
    mkLuarock = utils.mkLuarock;
    override = utils.override;
    luasystem = pkgs.luajitPackages.luasystem;
    inherit pkgs;
  };
  nvimDir = path.dir.nvim;
  initVimFile = "${nvimDir}/configuration.vim";
  luaPath = "${nvimDir}/?.lua;${nvimDir}/?/?.lua;${nvimDir}/?/init.lua";
  mkNeovim = utils.mkNeovim;
  packagePaths = utils.neovim.package.path luarocks;
  packageCPaths = utils.neovim.package.cpath luarocks;
  mkRc =
    {
      luaPath,
      packagePaths,
      packageCPaths,
      nvimDir,
      userRoot,
      initVimFile,
      rnvim,
      git,
      ctags,
    }:
    ''
      if not string.find(package.path, "${luaPath}", 1, true) then
        package.path = package.path .. ';' .. "${luaPath}"
      end

      package.path = "${packagePaths};" .. package.path
      package.cpath = "${packageCPaths};" .. package.cpath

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

      local nvim_dir  = "${nvimDir}"
      local user_root = "${userRoot}"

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
        vim.cmd.source "${initVimFile}"
        vim.cmd.colorscheme "catppuccin"

        require('lua-utils')
        require("configuration")

        vim.keymap.set("n", "<leader>lf", function()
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

      --- nvimcom workaround
      vim.opt.runtimepath:append("${rnvim}/share/nvim/site/pack/rnvim/start/R.nvim")
      vim.env.R_LIBS_SITE = "${rnvim}/r-library"
    '';
  myNeovim = mkNeovim {
    lua = pkgs.luajit;
    plugins = plugins;
    deps = packages ++ luarocks;
    config = mkRc {
      userRoot = path.dir.root;
      nvimDir = nvimDir;
      luaPath = luaPath;
      rnvim = rnvim;
      initVimFile = initVimFile;
      packagePaths = packagePaths;
      packageCPaths = packageCPaths;
      ctags = "${pkgs.ctags}";
      git = "${pkgs.git}";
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
