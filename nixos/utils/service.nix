{
  recursiveUpdate,
  when,
}:
let
  mkPersistentService =
    ExecStart: args:
    mkService ExecStart (
      args
      // {
        Restart = "on-failure";
      }
    );
  mkOneshotService =
    ExecStart: args:
    mkService ExecStart (
      args
      // {
        Type = "oneshot";
      }
    );
  mkService =
    ExecStart:
    {
      Wants ? [ ],
      WantedBy ? [ "multi-user.target" ],
      Description ? null,
      After ? [ ],
      Before ? [ ],
      PartOf ? [ ],
      Requires ? [ ],
      BindsTo ? [ ],
      ConditionEnvironment ? null,
      Type ? null,
      Restart ? null,
      RestartSec ? null,
      RestartPreventExitStatus ? null,
      StartLimitIntervalSec ? null,
      StartLimitBurst ? null,
      RemainAfterExit ? null,
      User ? null,
      Group ? null,
      WorkingDirectory ? null,
      Environment ? { },
      PATH ? [ ],
      ...
    }@args:
    let
      known = [
        "Wants"
        "WantedBy"
        "Description"
        "After"
        "Before"
        "PartOf"
        "Requires"
        "BindsTo"
        "ConditionEnvironment"
        "Type"
        "Restart"
        "RestartSec"
        "RestartPreventExitStatus"
        "StartLimitIntervalSec"
        "StartLimitBurst"
        "RemainAfterExit"
        "User"
        "Group"
        "WorkingDirectory"
        "Environment"
        "PATH"
      ];
    in
    recursiveUpdate {
      unitConfig = when.exists {
        inherit
          Description
          Wants
          After
          Before
          PartOf
          Requires
          BindsTo
          ConditionEnvironment
          StartLimitBurst
          StartLimitIntervalSec
          ;
      };
      serviceConfig = when.exists {
        inherit
          ExecStart
          Type
          Restart
          RestartPreventExitStatus
          RestartSec
          RemainAfterExit
          User
          Group
          WorkingDirectory
          ;
      };
      wantedBy = WantedBy;
      environment = Environment;
      path = PATH;
    } (removeAttrs args known);

in
{
  new = mkService;
  persistent = mkPersistentService;
  oneshot = mkOneshotService;
}
