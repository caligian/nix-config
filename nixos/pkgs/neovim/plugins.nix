{ vimPlugins }:
let
  native = with vimPlugins; [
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
in
native
