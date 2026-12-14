{
  user,
  pkgs,
  lib,
  config,
  options,
}:
let
  admin = import /etc/nixos/admin.nix {
    inherit
      user
      pkgs
      lib
      config
      ;
  };
  system = {
    importutils =
      name: args:
      let
        path = /etc/nixos/utils/${name}.nix;
      in
      import path args;
    import =
      name: args:
      let
        path = /etc/nixos/${name}.nix;
        restArgs = args // {
          inherit
            user
            pkgs
            lib
            utils
            config
            options
            ;
          path = admin.path;
          env = admin.env;
        };
      in
      import path restArgs;
    importpkg = name: args: system.import "pkgs/${name}" args;
    importprogram = name: args: system.import "programs/${name}" args;
    importservice = name: args: system.import "services/${name}" args;
    importall =
      fn: names:
      let
        results = map (name: {
          name = name;
          value = fn name { };
        }) names;
      in
      builtins.listToAttrs results;
    importpkgs = names: system.importall importpkg names;
    importservices = names: system.importall importservice names;
    importprograms = names: system.importall importprogram names;
  };
  source = system.import;
  importpkg = system.importpkg;
  importutils = system.importutils;
  importprogram = system.importprogram;
  importservice = system.importservice;
  importpkgs = system.importpkgs;
  importprograms = system.importprograms;
  importservices = system.importservices;
  overlay = importutils "overlay" {
    isString = builtins.isString;
    composeManyExtensions = lib.composeManyExtensions;
    mapAttrsToList = lib.mapAttrsToList;
    elemAt = builtins.elemAt;
    length = builtins.length;
    typeOf = builtins.typeOf;
    isFile = isFile;
  };
  desktop = importutils "desktop" {
    assertMsg = lib.assertMsg;
    isList = lib.isList;
    length = lib.length;
    isString = lib.isString;
    isAttrs = lib.isAttrs;
    elemAt = lib.elemAt;
    mapAttrsToList = lib.mapAttrsToList;
    makeDesktopItem = pkgs.makeDesktopItem;
  };
  service = importutils "service" {
    recursiveUpdate = lib.recursiveUpdate;
    when = when;
  };
  mkDerivation = importutils "derivation" {
    lib = lib;
    when = when;
    fetch = fetch;
    mkDerivation = pkgs.stdenv.mkDerivation;
  };
  mkLuarock = importutils "luarock" {
    buildLuaPackage = pkgs.luajitPackages.buildLuaPackage;
    buildLuarocksPackage = pkgs.luajitPackages.buildLuarocksPackage;
    when = when;
    fetch = fetch;
  };
  mkNeovim =
    {
      lua ? pkgs.luajit,
      plugins ? [ ],
      deps ? [ ],
      config ? "",
      extraLuaPackages ? ps: [ ],
      ...
    }@rest:
    let
      otherArgs = removeAttrs rest [
        "deps"
        "config"
        "lua"
        "plugins"
      ];
    in
    pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped (
      otherArgs
      // {
        inherit lua plugins extraLuaPackages;
        extraPackages = deps;
        luaRcContent = config;
      }
    );
  neovim = {
    new = mkNeovim;
    package.path =
      rocks:
      let
        mkPath = p: "${p}/share/lua/5.1/?.lua;${p}/share/lua/5.1/?/init.lua";
      in
      utils.join ";" (map mkPath rocks);
    package.cpath =
      rocks:
      let
        mkPath = p: "${p}/lib/lua/5.1/?.so";
      in
      utils.join ";" (map mkPath rocks);
  };
  nvim = neovim;
  make = {
    option = lib.mkOption;
    override = override;
    derivation = mkDerivation;
    luarock = mkLuarock;
    overlay = overlay;
    neovim = neovim;
    gnome = {
      keymap = gnome.keymap;
      keymaps = gnome.keymaps;
    };
    rPackages =
      deps:
      pkgs.rWrapper.override {
        packages = map (name: pkgs.rPackages.${name}) deps;
      };
  };
  mk = make;
  gnome = importutils "gnome" {
    elemAt = builtins.elemAt;
    isPath = builtins.isPath;
    readFile = builtins.readFile;
    length = builtins.length;
    genList = builtins.genList;
    writeShellScript = pkgs.writeShellScript;
    attrNames = builtins.attrNames;
    listToAttrs = builtins.listToAttrs;
  };
  fetch = {
    url =
      url: hash:
      pkgs.fetchurl {
        inherit url hash;
      };
    github =
      owner: repo:
      {
        commit,
        hash,
        submodules ? true,
        ...
      }@rest:
      pkgs.fetchFromGitHub (
        {
          owner = owner;
          repo = repo;
          rev = commit;
          hash = hash;
          fetchSubmodules = submodules;
        }
        // (removeAttrs rest [
          "commit"
          "hash"
          "submodules"
        ])
      );
  };
  when = {
    filter =
      specs:
      lib.filterAttrs (_: v: !(isNull v)) (
        lib.mapAttrs (
          _: spec:
          let
            cond = builtins.elemAt spec 0;
            value = builtins.elemAt spec 1;
          in
          if cond value then value else null
        ) specs
      );
    cond = cond: specs: lib.filterAttrs (_: v: cond v) specs;
    condition = when.cond;
    exists = specs: when.condition (x: !isNull x) specs;
  };
  optional = {
    list = lib.optional;
    attrs = lib.optionalAttrs;
  };
  merge = attrsList: builtins.foldl' (init: current: init // current) { } attrsList;
  rmerge = attrsList: builtins.foldl' (init: current: lib.recursiveUpdate init current) { } attrsList;
  packages = {
    vim = pkgs.vimPlugins;
    luajit = pkgs.luajitPackages;
    python = pkgs.python3Packages;
    r = pkgs.rPackages;
    perl = pkgs.perl5Packages;
  };
  override = dst: fn: dst.overrideAttrs fn;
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
  list = {
    inherit (lib)
      map
      filter
      any
      all
      sort
      take
      drop
      count
      partition
      groupBy
      flatten
      unique
      ;
    inherit (builtins) length head;
    reduce = lib.foldl';
    flatMap = lib.concatMap;
    find = lib.findFirst;
    imap = lib.imap0;
    join = lib.concatStringsSep;
    zipWith = lib.zipListsWith;
    contains = lib.elem;
    reverse = lib.reverseList;
    last = lib.last;
    range = lib.range;
  };
  str = {
    length = builtins.stringLength;
    isString = builtins.isString;
    contains = lib.strings.hasInfix;
    startsWith = lib.strings.hasPrefix;
    endsWith = lib.strings.hasSuffix;
    match = builtins.match;
    lower = lib.strings.toLower;
    upper = lib.strings.toUpper;
    trim = lib.strings.trim;
    slice = builtins.substring;
    rmPrefix = lib.strings.removePrefix;
    rmSuffix = lib.strings.removeSuffix;
    replace = builtins.replaceStrings;
    repeat = n: s: lib.strings.concatStrings (lib.lists.replicate n s);
    padLeft = lib.strings.fixedWidthString;
    split' = lib.strings.splitString;
    split = builtins.split;
    chars = lib.strings.stringToCharacters;
    lines = lib.strings.splitString "\n";
    join = lib.strings.concatStringsSep;
    joinMap = lib.strings.concatMapStringsSep;
    concat = lib.strings.concatStrings;
    unlines = lib.strings.concatLines;
    toStr = toString;
    fromBool = lib.strings.boolToString;
    toInt = lib.strings.toInt;
    when = lib.strings.optionalString;
    shellQuote = lib.strings.escapeShellArg;
    shellQuoteAll = lib.strings.escapeShellArgs;
    escapeRegex = lib.strings.escapeRegex;
  };
  attrs = {
    inherit (builtins) hasAttr;
    keys = builtins.attrNames;
    values = builtins.attrValues;
    fromList = builtins.listToAttrs;
    merge = lib.mergeAttrsList;
    rmerge = rmerge;
    map = lib.mapAttrs;
    map' = lib.mapAttrs';
    toList = lib.mapAttrsToList;
    filter = lib.filterAttrs;
    flatMap = lib.concatMapAttrs;
    has = builtins.hasAttr;
    get = builtins.getAttr;
    get' = lib.attrByPath;
    has' = lib.hasAttrByPath;
    remove = removeAttrs;
  };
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
  utils = {
    path = admin.path;
    env = admin.env;
    slurp = builtins.readFile;
    join = list.join;
    split = str.split;
    map = list.map;
    filter = list.filter;
    reduce = list.reduce;
    reverse = list.reverse;
    range = list.range;
    types = lib.types;

    mkGnomeKeymap = gnome.keymap;
    mkGnomeKeymaps = gnome.keymaps;
    mkDerivation = mkDerivation;
    mkLuarock = mkLuarock;
    mkScriptOverlay = overlay.script;
    mkAppOverlay = overlay.app;
    mkNeovim = mkNeovim;
    mkService = service.new;
    mkOption = lib.mkOption;

    inherit is;
    inherit
      source
      importutils
      importpkg
      importprogram
      importservice
      importpkgs
      importprograms
      importservices
      system
      ;
    inherit list attrs str;
    inherit user admin;
    inherit merge rmerge;
    inherit neovim nvim;
    inherit service;
    inherit desktop;
    inherit packages override;
    inherit when optional;
    inherit fetch;
    inherit make mk;
    inherit gnome;
    inherit gsub;
    inherit overlay;
    inherit
      isFile
      isDir
      isSymlink
      isFileType
      isValidPath
      ;
  };
in
utils // { utils = utils; }
