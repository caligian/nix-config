{
  utils,
  r-pkgs,
  python3,
  tree-sitter,
  neovim,
  nodejs,
  gcc,
  gnumake,
  git,
  ...
}:
let
  inherit (utils)
    pkgs-neovim
    make-neovim-github-plugin
    list-flatten
    with-lua-pkgs
    ;
  plugins = with pkgs-neovim; [
    # Git
    gitsigns-nvim
    gitignore-nvim
    lazygit-nvim
    vim-fugitive

    # Snippets
    luasnip
    LuaSnip-snippets-nvim
    friendly-snippets

    # Autocompletion
    blink-pairs
    blink-indent
    blink-cmp-spell
    blink-cmp-latex
    blink-cmp-dictionary
    blink-cmp
    blink-ripgrep-nvim

    # Telescope
    telescope-nvim
    telescope-project-nvim
    telescope-frecency-nvim
    telescope-fzf-native-nvim
    telescope-file-browser-nvim

    # Treesitter stuff
    nvim-treesitter
    nvim-treesitter-parsers.lua
    nvim-treesitter-parsers.luadoc
    nvim-treesitter-parsers.python
    nvim-treesitter-parsers.perl
    nvim-treesitter-parsers.bash
    nvim-treesitter-parsers.r
    nvim-treesitter-parsers.nix
    nvim-treesitter-parsers.sql
    nvim-treesitter-endwise
    nvim-treesitter-textobjects

    # Filetypes
    vimtex

    # Misc
    vim-suda
    leap-nvim
    which-key-nvim
    nvim-autopairs
    nvim-surround
    conform-nvim
    lazy-nvim
    comment-nvim
    neo-tree-nvim
    nui-nvim

    # Themes
    neomodern-nvim
    nightfox-nvim
    tokyonight-nvim
    catppuccin-nvim
    nvim-web-devicons
    base16-vim
    themery-nvim
    lualine-nvim

    # LSP
    tagbar
    undotree
    lsp-format-nvim
    nvim-lsp-file-operations
    nvim-lspconfig
    outline-nvim
  ];
  lua-deps = with-lua-pkgs (
    ps: with ps; [
      dkjson
      say
      mediator_lua
      nlua
      lua-term
      busted
      ldoc
      cjson
      luacheck
      luafilesystem
      luautf8
      luv
      penlight
      lpeg
      lpeg_patterns
      ansicolors
      sqlite
      luaposix
    ]
  );
  native-deps = [
    tree-sitter
    nodejs
    gcc
    gnumake
    git
    neovim
    r-pkgs
    lua-deps
  ];
  rnvim = make-neovim-github-plugin "R.nvim" {
    version = "1.0.0";
    owner = "R-nvim";
    repo = "R.nvim";
    commit = "c56ebe0f8445e251673981c40ac2d74659ecd6ed";
    hash = "sha256-RWEDjiHOGYULfTvfz8cSdFQREW23xtan9nKfGXD4bJk=";
    submodules = true;
    phase = {
      patch-post = ''
        ${python3}/bin/python3 - <<'EOF'
        from pathlib import Path

        path = Path("lua/r/server.lua")
        lines = path.read_text().splitlines(keepends=True)

        target = "".join(lines[373:392])
        assert 'vim.system(\n        { "make" }' in target, f"Unexpected target lines:\n{target}"

        del lines[373:392]
        path.write_text("".join(lines))
        EOF
      '';
      build = ''
        runHook preBuild

        set -o pipefail
        make -C rnvimserver
        [[ ! -x rnvimserver/rnvimserver ]] && echo "rnvimserver not found" && exit 1

        mkdir -p r-library rtmp
        TMPDIR="$PWD/rtmp" R CMD INSTALL --library="$PWD/r-library" nvimcom

        if [ -d tree-sitter-rout ]; then
          mkdir -p parser
          tree-sitter build -o parser/rout.so tree-sitter-rout
        fi

        runHook postBuild
      '';
    };
    deps = {
      native = native-deps;
    };
  };
in
list-flatten [
  plugins
  rnvim
]
