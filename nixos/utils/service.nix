{ attr-rmerge, attr-omit-null }:
let
  make-persistent-service =
    ExecStart: args:
    make-service ExecStart (
      args
      // {
        Restart = "on-failure";
      }
    );
  make-oneshot-service =
    ExecStart: args:
    make-service ExecStart (
      args
      // {
        Type = "oneshot";
      }
    );
  make-service =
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
        "ExecStart"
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
      specs = attr-rmerge [
        {
          unitConfig = attr-omit-null {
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
          serviceConfig = attr-omit-null {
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
        }
        (removeAttrs args known)
      ];
    in
    specs;
in
{
  make-service = make-service;
  make-oneshot-service = make-oneshot-service;
  make-persistent-service = make-persistent-service;
}
