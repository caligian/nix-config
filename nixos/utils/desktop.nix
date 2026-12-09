{
  assertMsg,
  isList,
  length,
  isString,
  isAttrs,
  elemAt,
  makeDesktopItem,
  mapAttrsToList,
  toPretty,
}:
let
  checkSpec =
    f: id: spec:
    assert assertMsg
      (isList spec && length spec == 2 && isString (elemAt spec 0) && isAttrs (elemAt spec 1))
      "desktop spec '${id}' must be [ \"exec\" { ... } ] (use { } for no extras), got: ${toPretty { } spec}";
    f id (elemAt spec 0) (elemAt spec 1);
  mkDesktopEntry =
    id: exec: spec:
    makeDesktopItem (
      {
        name = id;
        desktopName = id;
        inherit exec;
      }
      // spec
    );
  mkDesktopEntries = specs: mapAttrsToList (checkSpec mkDesktopEntry) specs;
in
{
  entry = mkDesktopEntry;
  entries = mkDesktopEntries;
}
