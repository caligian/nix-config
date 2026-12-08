{
  user,
  pkgs,
  lib,
}:
let
  admin = import /etc/nixos/admin.nix { inherit user pkgs lib; };
  optional = lib.optional;
  aoptional = lib.optionalAttrs;
  download =
    url: hash:
    pkgs.fetchurl {
      inherit url hash;
    };
  overridePackage = pkgSpec: fn: pkgSpec.overrideAttrs fn;
  mkService =
    {
      exec,
      wants ? [ ],
      desc ? null,
      after ? [ ],
      before ? [ ],
      belongs ? [ ],
      requires ? [ ],
      bind ? [ ],
      cond ? null,
      type ? null,
      restart ? null,
      persistent ? null,
      user ? null,
      group ? null,
      cwd ? null,
      env ? { },
      path ? [ ],
      ...
    }@args:
    let
      inherit (builtins) attrNames;
      opt = k: v: if v == null then { } else { ${k} = v; };
      listOpt = k: vs: if vs == [ ] then { } else { ${k} = vs; };
      envList = if env == { } then [ ] else map (k: "${k}=${env.${k}}") (attrNames env);
      unitConfig =
        (opt "Description" desc)
        // (listOpt "After" after)
        // (listOpt "Before" before)
        // (listOpt "PartOf" belongs)
        // (listOpt "Requires" requires)
        // (listOpt "BindsTo" bind)
        // (opt "ConditionEnvironment" cond);
      serviceConfig = {
        ExecStart = exec;
      }
      // (opt "Type" type)
      // (opt "Restart" restart)
      // (opt "RemainAfterExit" persistent)
      // (opt "User" user)
      // (opt "Group" group)
      // (opt "WorkingDirectory" cwd)
      // (listOpt "Environment" envList);
      passthrough = removeAttrs args [
        "desc"
        "after"
        "before"
        "belongs"
        "requires"
        "bind"
        "cond"
        "exec"
        "type"
        "restart"
        "persistent"
        "user"
        "group"
        "cwd"
        "env"
        "wants"
        "path"
      ];
    in
    {
      inherit unitConfig serviceConfig;
      wantedBy = if wants == [ ] then [ "multi-user.target" ] else wants;
    }
    // (listOpt "path" path)
    // passthrough;
  packages = {
    vim = pkgs.vimPlugins;
    luajit = pkgs.luajitPackages;
    python = pkgs.python3Packages;
    r = deps: pkgs.rWrapper.override { packages = map (name: pkgs.rPackages.${name}) deps; };
    override = {
      luajit = pkg: fn: overridePackage packages.luajit.${pkg} fn;
      python = pkg: fn: overridePackage packages.python.${pkg} fn;
    };
  };
  mkDesktopEntry =
    name: exec: spec:
    pkgs.writeTextDir "share/applications/${name}.desktop" (mkDesktop name exec spec);
  mkDesktopEtc =
    dir: specs:
    builtins.listToAttrs (
      map (name: {
        name = "xdg/${dir}/${name}.desktop";
        value.text =
          let
            spec = specs.${name};
            exec = builtins.elemAt spec 0;
            rest = if builtins.length spec > 1 then builtins.elemAt spec 1 else { };
          in
          if dir == "autostart" then mkAutostart name exec rest else mkDesktop name exec rest;
      }) (builtins.attrNames specs)
    );
  mkAutostartEtc = specs: mkDesktopEtc "autostart" specs;
  mkDesktopEntries =
    specs:
    map (
      id:
      let
        spec = specs.${id};
        exec = builtins.elemAt spec 0;
        rest = if builtins.length spec > 1 then builtins.elemAt spec 1 else { };
      in
      mkDesktopEntry id exec rest
    ) (builtins.attrNames specs);
  mkAutostart =
    name: exec:
    {
      type ? "Application",
      icon ? null, # Icon
      comment ? null, # Comment
      alias ? null, # GenericName
      startupNotify ? false, # StartupNotify
      terminal ? false, # Terminal
      categories ? [ ], # Categories=a;b;c;
      mime ? [ ], # MimeType=a;b;c;
      actions ? { },
      ...
    }@args:
    mkDesktop name exec (
      args
      // {
        inherit
          type
          icon
          comment
          alias
          startupNotify
          terminal
          categories
          mime
          actions
          ;
        autostart = true;
      }
    );
  mkDesktop =
    name: exec:
    {
      type ? "Application",
      icon ? null, # Icon
      comment ? null, # Comment
      alias ? null, # → GenericName
      startupNotify ? false, # StartupNotify
      terminal ? false, # Terminal
      categories ? [ ], # → Categories=a;b;c;
      mime ? [ ], # → MimeType=a;b;c;
      autostart ? false, # → X-GNOME-Autostart-enabled=true/false
      actions ? { },
      ...
    }@args:
    let
      inherit (builtins) attrNames concatStringsSep concatMap;
      kv = k: v: "${k}=${v}";
      boolStr = b: if b then "true" else "false";
      opt = k: v: if v == null then [ ] else [ "${k}=${v}" ];
      list = k: vs: if vs == null || vs == [ ] then [ ] else [ "${k}=${concatStringsSep ";" vs};" ];
      extra = removeAttrs args [
        "type"
        "actions"
        "icon"
        "comment"
        "alias"
        "startupNotify"
        "terminal"
        "categories"
        "mime"
        "autostart"
      ];
      actionIds = attrNames actions;
      renderAction =
        id:
        let
          a = actions.${id};
        in
        [
          ""
          "[Desktop Action ${id}]"
          (kv "Name" a.name)
          (kv "Exec" a.exec)
        ]
        ++ (map (k: kv k a.${k}) (
          attrNames (
            removeAttrs a [
              "name"
              "exec"
            ]
          )
        ));
    in
    concatStringsSep "\n" (
      [
        "[Desktop Entry]"
        (kv "Type" type)
        (kv "Name" name)
        (kv "Exec" exec)
      ]
      ++ opt "GenericName" alias
      ++ opt "Comment" comment
      ++ opt "Icon" icon
      ++ (if startupNotify == null then [ ] else [ "StartupNotify=${boolStr startupNotify}" ])
      ++ (if terminal == null then [ ] else [ "Terminal=${boolStr terminal}" ])
      ++ list "Categories" categories
      ++ list "MimeType" mime
      ++ (if autostart == null then [ ] else [ "X-GNOME-Autostart-enabled=${boolStr autostart}" ])
      ++ (map (k: kv k extra.${k}) (attrNames extra))
      ++ lib.optional (actionIds != [ ]) "Actions=${concatStringsSep ";" actionIds};"
      ++ concatMap renderAction actionIds
    )
    + "\n";
  mkLuarock =
    name:
    {
      version,
      owner,
      repo,
      commit,
      hash,
      rockspec ? null,
      requires ? [ ],
      deps ? [ ],
      propagate ? [ ],
      pre ? null,
      post ? null,
      install ? null,
      patch ? null,
      submodules ? true,
      build ? true,
    }:
    if isNull rockspec then
      pkgs.luajitPackages.buildLuaPackage (
        {
          pname = name;
          version = version;
          src = mkGithub owner repo {
            inherit
              commit
              hash
              submodules
              ;
          };
          nativeBuildInputs = requires;
          buildInputs = deps;
          propagatedBuildInputs = propagate;
          dontBuild = !build;
        }
        // aoptional (!(isNull install)) { installPhase = install; }
        // aoptional (!(isNull patch)) { patchPhase = patch; }
        // aoptional (!(isNull post)) { postFixup = post; }
        // aoptional (!(isNull pre)) { preFixup = pre; }
      )
    else if !(isNull install) || !(isNull patch) || !(isNull pre) then
      throw "mkLuarock: install/patch/pre cannot be used with rockspec (got '${name}')"
    else
      let
        rockUrl = rockspec.url or "mirror://luarocks/${name}-${version}.rockspec";
        rockHash = rockspec.hash;
      in
      pkgs.luajitPackages.buildLuarocksPackage (
        {
          pname = name;
          version = version;
          src = mkGithub owner repo {
            inherit
              commit
              hash
              submodules
              ;
          };
          knownRockspec = (download rockUrl rockHash).outPath;
          nativeBuildInputs = requires;
          buildInputs = deps;
          propagatedBuildInputs = propagate;
        }
        // aoptional (!(isNull post)) { postFixup = post; }
      );
  mkGithub =
    owner: repo:
    {
      commit,
      hash,
      submodules ? true,
    }:
    pkgs.fetchFromGitHub {
      owner = owner;
      repo = repo;
      rev = commit;
      hash = hash;
      fetchSubmodules = submodules;
    };
  mkDerivation =
    name:
    {
      version,
      owner,
      repo,
      commit,
      hash,
      submodules ? true,
      requires ? [ ],
      deps ? [ ],
      build ? true,
      patch ? null,
      install ? null,
      pre ? null,
      post ? null,
      desc ? "",
      homepage ? "",
      license ? lib.licenses.gpl3Plus,
      platforms ? lib.platforms.unix,
      propagate ? [ ],
    }:
    pkgs.stdenv.mkDerivation (
      {
        pname = name;
        version = version;
        src = mkGithub owner repo {
          inherit commit submodules hash;
        };
        propagatedBuildInputs = propagate;
        nativeBuildInputs = requires;
        buildInputs = deps;
        dontBuild = !build;
        meta = {
          description = desc;
          homepage = homepage;
          license = license;
          platforms = platforms;
        };
      }
      // aoptional (!(isNull patch)) { patchPhase = patch; }
      // aoptional (!(isNull install)) { installPhase = install; }
      // aoptional (!(isNull pre)) { preFixup = pre; }
      // aoptional (!(isNull post)) { postFixup = post; }
    );
  mkGnomeKeymap =
    index: name: spec:
    let
      keys = builtins.elemAt spec 0;
      run = builtins.elemAt spec 1;
      command =
        if builtins.isPath run then
          toString (pkgs.writeShellScript "gnome-kb-${toString index}" (builtins.readFile run))
        else
          run;
    in
    {
      name = "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom${toString index}";
      value = {
        inherit name;
        binding = keys;
        inherit command;
      };
    };
  mkGnomeKeymaps =
    specs:
    let
      names = lib.attrNames specs;
      entries = map (
        i:
        let
          name = builtins.elemAt names i;
          entry = mkGnomeKeymap i name specs.${name};
        in
        entry
      ) (builtins.genList (i: i) (builtins.length names));
    in
    (builtins.listToAttrs entries)
    // {
      "org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = builtins.genList (
        i: "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom${toString i}/"
      ) (builtins.length names);
    };
  safeReadFileType =
    src:
    if !(builtins.isPath src) then
      null
    else
      let
        result = builtins.tryEval (builtins.readFileType src);
      in
      if result.success then result.value else null;
  isFileType =
    src: type:
    let
      result = safeReadFileType src;
    in
    if !(isNull result) then result == type else false;
  isValidPath = src: !(isNull (safeReadFileType src));
  isFile = src: isFileType src "regular";
  isDir = src: isFileType src "directory";
  isSymlink = src: isFileType src "symlink";
  gsub =
    src: replacements:
    let
      varnames = map (name: "%${name}%") builtins.attrNames replacements;
      values = map toString (builtins.attrValues replacements);
      text =
        if builtins.isPath src then
          if isFile src then
            builtins.readFile src
          else if isValidPath src then
            throw "gsub: ${toString src} is a dir/symlink"
          else
            throw "gsub: path literal '${toString src}' does not exist"
        else
          toString src;
    in
    lib.replaceStrings varnames values text;
  mkAppOverlay =
    overlayName: interpreter: scriptName:
    { ... }@args:
    if !(builtins.isString scriptName) then
      throw "mkAppOverlay: scriptName must be a string, got a ${builtins.typeOf scriptName}"
    else
      final: prev:
      let
        appArgs = {
          name = overlayName;
          text = ''
            exec ${interpreter} /etc/nixos/include/${scriptName} "$@"
          '';
        }
        // args;
      in
      {
        ${overlayName} = prev.writeShellApplication appArgs;
      };
  mkAppOverlays =
    specs:
    lib.composeManyExtensions (
      lib.mapAttrsToList (
        overlayName: spec:
        let
          argsLen = builtins.length spec;
        in
        if argsLen < 2 || argsLen > 3 then
          throw "mkAppOverlays: expected [interpreter scriptName (optionalAttrs)], got list of length ${toString argsLen}"
        else
          mkAppOverlay overlayName (builtins.elemAt spec 0) (builtins.elemAt spec 1) (
            if argsLen == 3 then builtins.elemAt spec 2 else { }
          )
      ) specs
    );
  mkScriptOverlay =
    overlayName: interpreter: scriptName:
    if !(builtins.isString scriptName) then
      throw "mkScriptOverlay: scriptName must be a string, got a ${builtins.typeOf scriptName}"
    else
      final: prev: {
        ${overlayName} = prev.writeShellScriptBin overlayName ''
          exec ${interpreter} /etc/nixos/include/${scriptName} "$@"
        '';
      };
  mkScriptOverlays =
    specs:
    lib.composeManyExtensions (
      lib.mapAttrsToList (
        overlayName: spec:
        if builtins.length spec != 2 then
          throw "mkScriptOverlays: expected [interpreter scriptName], got list of length ${toString (builtins.length spec)}"
        else
          mkScriptOverlay overlayName (builtins.elemAt spec 0) (builtins.elemAt spec 1)
      ) specs
    );

in
{
  path = admin.path;
  env = admin.env;
  len = builtins.length;
  keys = builtins.attrNames;
  values = builtins.attrValues;
  get = builtins.getAttr;
  has = builtins.hasAttr;
  at = builtins.elemAt;
  slurp = builtins.readFile;
  reduce = builtins.foldl';
  amap = builtins.mapAttrs;
  join = builtins.concatStringsSep;
  split = builtins.split;
  map = map;
  unset = removeAttrs;
  flatten = lib.flatten;
  last = lib.list;

  is = {
    path = builtins.isPath;
    validPath = isValidPath;
    file = isFile;
    dir = isDir;
    symlink = isSymlink;
    null = isNull;
    attrs = builtins.isAttrs;
    float = builtins.isFloat;
    string = builtins.isString;
    str = builtins.isString;
    list = builtins.isList;
    int = builtins.isInt;
    function = builtins.isFunction;
    fun = builtins.isFunction;
    bool = builtins.isBool;
  };

  inherit user;
  inherit admin;
  inherit mkService;
  inherit
    mkDesktop
    mkDesktopEntries
    mkDesktopEntry
    mkDesktopEtc
    mkAutostart
    mkAutostartEtc
    ;
  inherit overridePackage packages;
  inherit optional aoptional;
  inherit download;
  inherit mkLuarock;
  inherit mkGithub mkDerivation;
  inherit mkGnomeKeymap mkGnomeKeymaps;
  inherit gsub;
  inherit mkScriptOverlay mkScriptOverlays;
  inherit mkAppOverlay mkAppOverlays;
  inherit
    isFile
    isDir
    isSymlink
    isFileType
    isValidPath
    ;
}
