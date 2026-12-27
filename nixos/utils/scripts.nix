{
  attr-rm,
  # attr-rename',
  writeTextFile,
  make-derivation,
  makeWrapper,
  makeBinPath,
  attr-to-list,
  list-join,
  escapeShellArg,
  escapeShellArgs,
}:
let
  read-file = builtins.readFile;
  wrap-program =
    name: inputs:
    {
      env ? { },
    }:
    let
      wrapperArgs = [
        "--prefix"
        "PATH"
        ":"
        (makeBinPath inputs)
      ]
      ++ list-join (
        attr-to-list (k: v: [
          "--set"
          k
          "${v}"
        ]) env
      );
    in
    ''wrapProgram "$out/bin/"${escapeShellArg name} ${escapeShellArgs wrapperArgs} '';
  write-file =
    name: text:
    {
      executable ? false,
      phase ? {
        check = "";
      },
      ...
    }@base-args:
    let
      script = if builtins.isPath text then builtins.readFile text else text;
      known = [
        "version"
        "executable"
        "phase"
      ];
      rest-args = attr-rm known base-args;
      args = (
        {
          inherit name executable;
          text = script;
          checkPhase = phase.check or "";
        }
        // rest-args
      );
    in
    writeTextFile args;
  write-bin =
    name: text-or-file: base-args:
    let
      args = {
        executable = true;
        destination = "/bin/${name}";
      }
      // base-args
      // {
        meta = {
          mainProgram = name;
        }
        // (base-args.meta or { });
      }

      ;
    in
    if builtins.isPath text-or-file then
      write-file name (read-file text-or-file) args
    else
      write-file name text-or-file args;
  write-wrapped-bin =
    name: text-or-file:
    {
      deps ? {
        native = [ ];
      },
      env ? { },
      ...
    }@base-args:
    let
      bin-path =
        if builtins.isString text-or-file then
          "${write-file name text-or-file { executable = true; }}"
        else
          text-or-file;
      drv-args = attr-rm [ "deps" "env" ] base-args;
      native-inputs = (deps.native or [ ]) ++ [ makeWrapper ];
      args = drv-args // {
        deps = deps // {
          native = native-inputs;
        };
        dont = (base-args.dont or { }) // {
          unpack = true;
        };
        phase = (drv-args.phase or { }) // {
          install = ''
            runHook preInstall
            install -Dm755 ${bin-path} "$out/bin/"${escapeShellArg name}
            ${wrap-program name (deps.build or [ ]) { inherit env; }}
            runHook postInstall
          '';
        };
        main-program = name;
      };
    in
    make-derivation name args;
in
{
  inherit write-file write-bin write-wrapped-bin read-file;
}
