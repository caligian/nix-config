{
  fakeHash,
  buildVimPlugin,
  fetch-github,
  attr-rename',
  attr-rm,
  list-join,
  luajit,
  wrapNeovimUnstable,
  neovim-unwrapped,
}:
let
  make-neovim-plugin =
    name:
    {
      version,
      src,
      phase ? {
        patch-post = null;
        patch-pre = null;
        build = null;
      },
      deps ? {
        native = [ ];
      },
      ...
    }@base-args:
    let
      rest-args = attr-rm [
        "version"
        "src"
        "phase"
        "deps"
      ] base-args;
    in
    buildVimPlugin (
      {
        inherit src version;
        pname = name;
      }
      // rest-args
      // (attr-rename' {
        postPatch = "patch-post";
        prePatch = "patch-pre";
        buildPhase = "build";
      } phase)
      // (attr-rename' {
        nativeBuildInputs = "native";
      } deps)
    );
  make-neovim-github-plugin =
    name:
    {
      version,
      owner,
      repo,
      commit,
      hash ? fakeHash,
      submodules ? true,
      ...
    }@base-args:
    make-neovim-plugin name (
      {
        inherit version;
        src = fetch-github owner repo {
          inherit commit hash submodules;
        };
      }
      // (attr-rm [ "owner" "repo" "commit" "hash" "submodules" ] base-args)
    );
  make-neovim =
    {
      lua ? luajit,
      plugins ? [ ],
      deps ? {
        lua = (ps: [ ]);
        build = [ ];
      },
      config ? "",
      ...
    }@base-args:
    let
      args = attr-rm [
        "deps"
        "config"
        "lua"
        "plugins"
      ] base-args;
    in
    wrapNeovimUnstable neovim-unwrapped (
      args
      // {
        inherit lua plugins;
        extraPackages = deps.build or [ ];
        extraLuaPackages = deps.lua or (ps: [ ]);
        luaRcContent = config;
      }
    );
  make-neovim-package-path =
    rocks:
    let
      mkPath = p: "${p}/share/lua/5.1/?.lua;${p}/share/lua/5.1/?/init.lua";
    in
    list-join ";" (map mkPath rocks);
  make-neovim-package-cpath =
    rocks:
    let
      mkPath = p: "${p}/lib/lua/5.1/?.so";
    in
    list-join ";" (map mkPath rocks);

in
{
  inherit make-neovim;
  inherit make-neovim-plugin make-neovim-github-plugin;
  inherit make-neovim-package-cpath make-neovim-package-path;
  make-neovim-path = make-neovim-package-path;
  make-neovim-cpath = make-neovim-package-cpath;
}
