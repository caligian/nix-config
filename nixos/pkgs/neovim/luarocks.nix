{
  utils,
  luajitPackages,
  luasystem,
  neovim,
  glibc,
  ...
}:
let
  inherit (utils) override list-flatten make-lua-github-pkg;
  native = with luajitPackages; [
    penlight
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
  ];
  custom = [
    (override luasystem (old: {
      preConfigure = (old.preConfigure or "") + ''
        export RT_DIR=${glibc.out}
      '';
    }))

    (make-lua-github-pkg "lpath" {
      version = "0.4.0-1";
      owner = "starwing";
      repo = "lpath";
      commit = "cdc573e8bf3fabe67e67a41651de1b2da93f306c";
      hash = "sha256-d1xV0j2vcyyC3+xfp2RWsJs4ChDmAX6feBbY8KdFjYU=";
      rockspec = {
        url = "mirror://luarocks/lpath-0.4.0-1.rockspec";
        hash = "sha256-6lMblY3GkvUE27T8Mx6chWGg5A5c5nq5RfbNZET6Dss=";
      };
    })

    (make-lua-github-pkg "inspect" {
      version = "a8ca312";
      owner = "kikito";
      repo = "inspect.lua";
      commit = "a8ca3120dfec48801036eaeff9335ab7a096dd24";
      hash = "sha256-2+voC5OcNuuaSZu0KNK64vtHHxDWr1slejF0ToVeDCI=";
      build = false;
      phase.install = ''
        mkdir -p $out/share/lua/5.1
        cp inspect.lua $out/share/lua/5.1/
      '';
    })
  ];
in
list-flatten [
  native
  custom
  neovim
]
