{
  attr-rm,
  attr-rename,
  attr-omit-null,
  makeDesktopItem,
}:
name: { Name, ... }@specs:
let
  rest-args = attr-rm [
    "Type"
    "Version"
    "Name"
    "GenericName"
    "NoDisplay"
    "Comment"
    "Icon"
    "OnlyShowIn"
    "NotShowIn"
    "DBusActivatable"
    "TryExec"
    "Exec"
    "Path"
    "Terminal"
    "Actions"
    "MimeType"
    "Categories"
    "Implements"
    "Keywords"
    "StartupNotify"
    "StartupWMClass"
    "URL"
    "PrefersNonDefaultGPU"
    "SingleMainWindow"
  ] specs;
in
makeDesktopItem {
  inherit name;
  desktopName = Name;
}
// (
  attr-omit-null (
    attr-rename {
      type = "Type";
      version = "Version";
      genericName = "GenericName";
      noDisplay = "NoDisplay";
      comment = "Comment";
      icon = "Icon";
      onlyShowIn = "OnlyShowIn";
      notShowIn = "NotShowIn";
      dbusActivable = "DBusActivatable";
      tryExec = "TryExec";
      exec = "Exec";
      path = "Path";
      terminal = "Terminal";
      actions = "Actions";
      mimeTypes = "MimeType";
      categories = "Categories";
      implements = "Implements";
      keywords = "Keywords";
      startupNotify = "StartupNotify";
      startupWMClass = "StartupWMClass";
      url = "URL";
      preferNonDefaultGPU = "PrefersNonDefaultGPU";
      singleMainWindow = "SingleMainWindow";
    } specs
  )
  // rest-args
)
