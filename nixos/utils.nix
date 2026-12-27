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

  utils-script = require-utils "scripts" {
    inherit
      attr-rm
      make-derivation
      attr-to-list
      list-join
      ;
    writeTextFile = pkgs.writeTextFile;
    makeWrapper = pkgs.makeWrapper;
    makeBinPath = pkgs.lib.makeBinPath;
    escapeShellArg = pkgs.lib.escapeShellArg;
    escapeShellArgs = pkgs.lib.escapeShellArgs;
  };

  utils-fetch = require-utils "fetch" {
    inherit
      attr-rm
      attr-rename'
      attr-merge
      ;
    fetchurl = pkgs.fetchurl;
    fetchFromGitHub = pkgs.fetchFromGitHub;
    fetchgit = pkgs.fetchgit;
    fetchPypi = pkgs.fetchPypi;
    fakeHash = pkgs.lib.fakeHash;
    gitConfigFile = pkgs.config.gitConfigFile;
  };

  utils-lua = require-utils "lua" {
    inherit
      fetch-github
      fetch-url
      attr-rename'
      is-null
      attr-rm
      ;
    buildLuaPackage = pkgs.luajitPackages.buildLuaPackage;
    buildLuarocksPackage = pkgs.luajitPackages.buildLuarocksPackage;
  };

  utils-python = require-utils "python" {
    inherit attr-rm attr-rename';
    inherit fetch-pypi fetch-github;
    fakeHash = lib.fakeHash;
    buildPythonPackage = pkgs.python3Packages.buildPythonPackage;
  };

  utils-neovim = require-utils "neovim" {
    inherit
      attr-rename'
      attr-rm
      list-join
      fetch-github
      ;
    fakeHash = lib.fakeHash;
    buildVimPlugin = pkgs.vimUtils.buildVimPlugin;
    wrapNeovimUnstable = pkgs.wrapNeovimUnstable;
    luajit = pkgs.luajit;
    neovim-unwrapped = pkgs.neovim-unwrapped;
  };

  utils-gnome = require-utils "gnome" {
    elemAt = builtins.elemAt;
    isPath = builtins.isPath;
    readFile = builtins.readFile;
    length = builtins.length;
    genList = builtins.genList;
    writeShellScript = pkgs.writeShellScript;
    attrNames = builtins.attrNames;
    listToAttrs = builtins.listToAttrs;
  };

  overlay = require-utils "overlay" {
    isString = builtins.isString;
    composeManyExtensions = lib.composeManyExtensions;
    mapAttrsToList = lib.mapAttrsToList;
    elemAt = builtins.elemAt;
    length = builtins.length;
    typeOf = builtins.typeOf;
    isFile = lib.pathIsRegularFile;
  };

  make-derivation = require-utils "derivation" {
    inherit attr-omit-null attr-rename';
    lib-licenses = lib.licenses;
    lib-platforms = lib.platforms;
    mkDerivation = pkgs.stdenv.mkDerivation;
  };

  make-desktop-item = require-utils "desktop" {
    inherit attr-rm attr-rename attr-omit-null;
    makeDesktopItem = pkgs.makeDesktopItem;
  };

  utils-service = require-utils "service" {
    inherit attr-omit-null attr-rmerge;
  };

  gvariant = (
    with lib.gvariant;
    {
      type = {
        array-of = type.arrayOf;
        maybe-of = type.maybeOf;
        tuple-of = type.tupleOf;
        string = type.string;
      };
      make-int32 = mkInt32;
      make-int16 = mkInt16;
      make-double = mkDouble;
      make-uint32 = mkUint32;
      make-empty-array = mkEmptyArray;
      make-tuple = mkTuple;
      make-dict-entry = mkDictionaryEntry;
      make-value = mkValue;
      make-string = mkString;
    }
  );

  # Script
  write-file = utils-script.write-file;
  write-bin = utils-script.write-bin;
  write-wrapped-bin = utils-script.write-wrapped-bin;
  read-file = utils-script.read-file;

  # systemd-services
  make-service = utils-service.make-service;
  make-persistent-service = utils-service.make-persistent-service;
  make-oneshot-service = utils-service.make-oneshot-service;

  # overlays
  make-overlay-script = overlay.script;
  make-overlay-scripts = overlay.scripts;
  make-overlay-app = overlay.app;
  make-overlay-apps = overlay.apps;

  # gnome keymaps
  make-gnome-keymap = utils-gnome.make-gnome-keymap;
  make-gnome-keymaps = utils-gnome.make-gnome-keymaps;

  # Require files
  require =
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
  require-utils =
    name: args:
    let
      path = /etc/nixos/utils/${name}.nix;
    in
    import path args;
  require-pkg = name: args: require "pkgs/${name}" args;
  require-program = name: args: require "programs/${name}" args;
  require-service = name: args: require "services/${name}" args;
  require-all =
    fn: names:
    let
      results = map (name: {
        name = name;
        value = fn name { };
      }) names;
    in
    builtins.listToAttrs results;
  require-pkgs = names: require-all require-pkg names;
  require-services = names: require-all require-service names;
  require-programs = names: require-all require-program names;
  utils-require = {
    inherit
      require
      require-pkgs
      require-services
      require-programs
      require-utils
      ;
  };

  # Python packages
  make-python-pkg = utils-python.make-python-pkg;
  make-python-pypi-pkg = utils-python.make-python-pypi-pkg;
  make-python-github-pkg = utils-python.make-python-github-pkg;

  # Lua & Neovim
  make-lua-pkg = utils-lua.make-lua-pkg;
  make-lua-github-pkg = utils-lua.make-lua-github-pkg;
  make-neovim = utils-neovim.make-neovim;
  make-neovim-plugin = utils-neovim.make-neovim-plugin;
  make-neovim-package-path = utils-neovim.make-neovim-package-path;
  make-neovim-package-cpath = utils-neovim.make-neovim-package-cpath;
  make-neovim-github-plugin = utils-neovim.make-neovim-github-plugin;
  make-neovim-path = utils-neovim.make-neovim-package-path;
  make-neovim-cpath = utils-neovim.make-neovim-package-cpath;

  make-option = lib.mkOption;
  make-override = override;

  # Interpreter with packages
  with-r-pkgs =
    deps:
    pkgs.rWrapper.override {
      packages = map (name: pkgs.rPackages.${name}) deps;
    };
  with-python-pkgs = pkg-maker: pkgs.python3.withPackages pkg-maker;
  with-perl-pkgs = pkgs-maker: pkgs.perl.withPackages pkgs-maker;
  with-lua-pkgs = pkgs-maker: pkgs.luajit.withPackages pkgs-maker;

  # Fetch stuff
  fetch-url = utils-fetch.fetch-url;
  fetch-git = utils-fetch.fetch-git;
  fetch-github = utils-fetch.fetch-github;
  fetch-pypi = utils-fetch.fetch-pypi;

  # Misc
  get-exe-path = lib.getExe;
  opt-list = lib.optional;
  opt-attr = lib.optionalAttrs;
  override = dst: fn: dst.overrideAttrs fn;
  safe = builtins.tryEval;
  safe-read-filetype =
    src: if builtins.isPath src && builtins.pathExists src then builtins.readFileType src else null;

  # Predicates
  is-filetype =
    src: type:
    let
      result = safe-read-filetype src;
    in
    if !(isNull result) then result == type else false;
  is-ft = is-filetype;
  is-valid-path = src: !(isNull (safe-read-filetype src));
  is-file = src: is-filetype src "regular";
  is-dir = src: is-filetype src "directory";
  is-symlink = src: is-filetype src "symlink";
  is-path = builtins.isPath;
  is-null = isNull;
  is-attrs = builtins.isAttrs;
  is-float = builtins.isFloat;
  is-string = builtins.isString;
  is-str = builtins.isString;
  is-list = builtins.isList;
  is-int = builtins.isInt;
  is-function = builtins.isFunction;
  is-fun = builtins.isFunction;
  is-bool = builtins.isBool;

  # Lists
  list-nth = i: lst: builtins.elemAt lst i;
  list-last =
    lst: if (list-length lst) > 0 then builtins.elemAt lst ((list-length lst) - 1) else null;
  list-length = builtins.length;
  list-head = builtins.head;
  list-reduce = lib.foldl';
  list-concat = lib.concatMap;
  list-find = lib.findFirst;
  list-imap = lib.imap0;
  list-join = lib.concatStringsSep;
  list-zip = lib.zipListsWith;
  list-contains = lib.elem;
  list-reverse = lib.reverseList;
  list-range = lib.range;
  list-map = lib.map;
  list-filter = lib.filter;
  list-any = lib.any;
  list-all = lib.all;
  list-sort = lib.sort;
  list-take = lib.take;
  list-drop = lib.drop;
  list-count = lib.count;
  list-partition = lib.partition;
  list-group-by = lib.groupBy;
  list-flatten = lib.flatten;
  list-unique = lib.unique;
  list-first = lst: list-nth 0 lst;
  list-to-attr = builtins.listToAttrs;
  list-shift = xs: {
    value = builtins.head xs;
    rest = builtins.tail xs;
  };
  list-pop = xs: {
    value = lib.last xs;
    rest = lib.init xs;
  };

  # Strings
  str-gsub =
    replacements: str:
    let
      varnames = map (name: "%${name}%") builtins.attrNames replacements;
      values = map toString (builtins.attrValues replacements);
      text =
        if builtins.isPath str then
          if is-file str then
            builtins.readFile str
          else if is-valid-path str then
            throw "gsub: ${toString str} is a dir/symlink"
          else
            throw "gsub: path literal '${toString str}' does not exist"
        else
          toString str;
    in
    lib.replaceStrings varnames values text;
  str-length = builtins.stringLength;
  str-contains = lib.strings.hasInfix;
  str-starts-with = lib.strings.hasPrefix;
  str-ends-with = lib.strings.hasSuffix;
  str-match = builtins.match;
  str-lower = lib.strings.toLower;
  str-upper = lib.strings.toUpper;
  str-trim = lib.strings.trim;
  str-slice = builtins.substring;
  str-rm-prefix = lib.strings.removePrefix;
  str-rm-suffix = lib.strings.removeSuffix;
  str-replace = builtins.replaceStrings;
  str-repeat = n: s: lib.strings.concatStrings (lib.lists.replicate n s);
  str-leftpad = lib.strings.fixedWidthString;
  str-split' = lib.strings.splitString;
  str-split = builtins.split;
  str-chars = lib.strings.stringToCharacters;
  str-lines = lib.strings.splitString "\n";
  str-join = lib.strings.concatStringsSep;
  str-join-map = lib.strings.concatMapStringsSep;
  str-concat = lib.strings.concatStrings;
  str-concat-lines = lib.strings.concatLines;
  str-from-bool = lib.strings.boolToString;
  str-to-int = lib.strings.toInt;
  str-when = lib.strings.optionalString;
  str-shell-quote = lib.strings.escapeShellArg;
  str-shell-quote-all = lib.strings.escapeShellArgs;
  str-escape-regex = lib.strings.escapeRegex;
  str-len = builtins.stringLength;
  str-rep = str-repeat;
  to-str = toString;

  # dict operations
  attr-select =
    keys: attr:
    let
      mapper = key: {
        name = key;
        value = attr-get key attr;
      };
      required = builtins.filter (key: attr-has key attr) keys;
    in
    builtins.listToAttrs (list-map mapper required);
  attr-select' = keys: attr: attr-omit-null (attr-select keys attr);
  attr-rename = renames: set: builtins.mapAttrs (_: key: attr-get' key set) renames;
  attr-rename' = renames: set: (attr-omit-null (attr-rename renames set));
  attr-omit-null = attr: attr-filter (_: value: value != null) attr;
  attr-merge = attrsList: builtins.foldl' (init: current: init // current) { } attrsList;
  attr-rmerge =
    attrsList: builtins.foldl' (init: current: lib.recursiveUpdate init current) { } attrsList;
  attr-keys = builtins.attrNames;
  attr-values = builtins.attrValues;
  attr-from-list = builtins.listToAttrs;
  attr-map = lib.mapAttrs;
  attr-map' = lib.mapAttrs';
  attr-to-list = lib.mapAttrsToList;
  attr-filter = lib.filterAttrs;
  attr-concat = lib.concatMapAttrs;
  attr-has = builtins.hasAttr;
  attr-get = builtins.getAttr;
  attr-get' = key: attrs: if attr-has key attrs then attr-get key attrs else null;
  attr-get-path = lib.attrByPath;
  attr-has-path = lib.hasAttrByPath;
  attr-rm = keys: attr: removeAttrs attr keys;
  attr-keep =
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
  utils-data = {
    inherit
      is-ft
      is-file
      is-dir
      is-symlink
      is-path
      is-null
      is-attrs
      is-float
      is-str
      is-list
      is-int
      is-fun
      is-bool
      is-string
      is-function
      is-valid-path
      ;

    inherit
      list-first
      list-last
      list-shift
      list-pop
      list-nth
      list-length
      list-head
      list-reduce
      list-concat
      list-find
      list-imap
      list-join
      list-zip
      list-contains
      list-reverse
      list-range
      list-map
      list-filter
      list-any
      list-all
      list-sort
      list-take
      list-drop
      list-count
      list-partition
      list-to-attr
      list-group-by
      list-flatten
      list-unique
      ;

    inherit
      str-length
      str-len
      str-contains
      str-starts-with
      str-ends-with
      str-match
      str-lower
      str-upper
      str-trim
      str-slice
      str-rm-prefix
      str-rm-suffix
      str-replace
      str-repeat
      str-rep
      str-leftpad
      str-split
      str-split'
      str-chars
      str-lines
      str-join
      str-join-map
      str-concat
      str-concat-lines
      str-from-bool
      str-to-int
      str-when
      str-shell-quote
      str-shell-quote-all
      str-escape-regex
      str-gsub
      to-str
      ;

    inherit
      attr-merge
      attr-keys
      attr-values
      attr-from-list
      attr-map
      attr-map'
      attr-to-list
      attr-filter
      attr-concat
      attr-has
      attr-has-path
      attr-get
      attr-get'
      attr-get-path
      attr-rm
      attr-keep
      attr-omit-null
      attr-rmerge
      attr-select
      attr-select'
      attr-rename
      attr-rename'
      ;

    rename = attr-rename;
    rename' = attr-rename';
    select = attr-select;
    has = attr-has;
    has-path = attr-has-path;
    get = attr-get;
    get' = attr-get';
    get-path = attr-get-path;
    join = list-join;
    merge = attr-merge;
    rmerge = attr-rmerge;
    keys = attr-keys;
    values = attr-values;
    nth = list-nth;
    split = str-split;
    split' = str-split';
  };

  utils = utils-data // {
    path = admin.path;
    env = admin.env;

    pkgs-luajit = pkgs.luajit;
    pkgs-python = pkgs.python3;
    pkgs-neovim = pkgs.vimPlugins;
    pkgs-perl = pkgs.perl5Packages;
    pkgs-tmux = pkgs.tmuxPlugins;

    inherit admin get-exe-path;

    inherit
      pkgs
      lib
      config
      options
      ;

    inherit
      make-derivation
      make-desktop-item
      make-service
      make-persistent-service
      make-oneshot-service
      make-overlay-script
      make-overlay-scripts
      make-overlay-app
      make-overlay-apps
      make-gnome-keymap
      make-gnome-keymaps
      make-option
      make-override
      make-lua-pkg
      make-lua-github-pkg
      make-neovim
      make-neovim-package-cpath
      make-neovim-package-path
      make-neovim-cpath
      make-neovim-path
      make-neovim-plugin
      make-neovim-github-plugin
      make-python-pkg
      make-python-pypi-pkg
      make-python-github-pkg
      ;

    inherit
      require
      require-pkg
      require-program
      require-service
      require-pkgs
      require-services
      require-programs
      ;

    inherit opt-list opt-attr;
    inherit override;
    inherit safe;

    inherit
      with-lua-pkgs
      with-perl-pkgs
      with-python-pkgs
      with-r-pkgs
      ;

    inherit
      fetch-git
      fetch-github
      fetch-pypi
      fetch-url
      ;

    inherit
      write-file
      write-bin
      write-wrapped-bin
      read-file
      ;

    inherit
      utils-script
      utils-require
      utils-neovim
      utils-fetch
      utils-lua
      utils-gnome
      utils-data
      utils-service
      ;

    inherit gvariant;
  };
in
utils
