{
  # pkgs,
  path,
  gvariant,
  gvariant-type,
  make-gnome-keymaps,
  ...
}:
let
  empty = gvariant.make-empty-array gvariant-type.string;
  wm = {
    maximize = [ "<Super>m" ];
    minimize = [ "<Super>n" ];
    activate-window-menu = empty;
    always-on-top = empty;
    begin-move = empty;
    begin-resize = [ "<Super>r" ];
    close = [ "<Super>q" ];
    cycle-group = empty;
    cycle-group-backward = empty;
    cycle-panels = empty;
    cycle-panels-backward = empty;
    cycle-windows = empty;
    cycle-windows-backward = empty;
    lower = empty;
    maximize-horizontally = empty;
    maximize-vertically = empty;
    move-to-center = empty;
    move-to-corner-ne = empty;
    move-to-corner-nw = empty;
    move-to-corner-se = empty;
    move-to-corner-sw = empty;
    move-to-monitor-down = empty;
    move-to-monitor-left = [ "<Super><Shift>bracketleft" ];
    move-to-monitor-right = [ "<Super><Shift>bracketright" ];
    move-to-monitor-up = empty;
    move-to-side-e = empty;
    move-to-side-n = empty;
    move-to-side-s = empty;
    move-to-side-w = empty;
    move-to-workspace-1 = [ "<Shift><Super>1" ];
    move-to-workspace-2 = [ "<Shift><Super>2" ];
    move-to-workspace-3 = [ "<Shift><Super>3" ];
    move-to-workspace-4 = [ "<Shift><Super>4" ];
    move-to-workspace-5 = [ "<Shift><Super>5" ];
    move-to-workspace-6 = [ "<Shift><Super>6" ];
    move-to-workspace-7 = [ "<Shift><Super>7" ];
    move-to-workspace-8 = [ "<Shift><Super>8" ];
    move-to-workspace-9 = [ "<Shift><Super>9" ];
    move-to-workspace-10 = [ "<Shift><Super>0" ];
    move-to-workspace-11 = empty;
    move-to-workspace-12 = empty;
    move-to-workspace-down = empty;
    move-to-workspace-last = [ "<Super><Shift>End" ];
    move-to-workspace-left = [ "<Shift><Super>comma" ];
    move-to-workspace-right = [ "<Shift><Super>period" ];
    move-to-workspace-up = empty;
    panel-main-menu = empty;
    panel-run-dialog = empty;
    raise = empty;
    raise-or-lower = empty;
    set-spew-mark = empty;
    show-desktop = empty;
    switch-applications = [ "<Super>Tab" ];
    switch-applications-backward = [ "<Shift><Super>Tab" ];
    switch-group = empty;
    switch-group-backward = empty;
    switch-input-source = empty;
    switch-input-source-backward = empty;
    switch-panels = empty;
    switch-panels-backward = empty;
    switch-to-workspace-1 = [ "<Super>1" ];
    switch-to-workspace-2 = [ "<Super>2" ];
    switch-to-workspace-3 = [ "<Super>3" ];
    switch-to-workspace-4 = [ "<Super>4" ];
    switch-to-workspace-5 = [ "<Super>5" ];
    switch-to-workspace-6 = [ "<Super>6" ];
    switch-to-workspace-7 = [ "<Super>7" ];
    switch-to-workspace-8 = [ "<Super>8" ];
    switch-to-workspace-9 = [ "<Super>9" ];
    switch-to-workspace-10 = [ "<Super>0" ];
    switch-to-workspace-11 = empty;
    switch-to-workspace-12 = empty;
    switch-to-workspace-down = empty;
    switch-to-workspace-last = empty;
    switch-to-workspace-left = [ "<Super>comma" ];
    switch-to-workspace-right = [ "<Super>period" ];
  };
  custom = make-gnome-keymaps {
    guake = [
      "<Super>slash"
      "guake"
    ];
    terminal = [
      "<Super>Return"
      "kgx"
    ];
    firefox = [
      "<Super>b"
      "firefox --new-window"
    ];
    chromium = [
      "<Super>c"
      "chromium"
    ];
    neovide = [
      "<Shift><Super>Return"
      "neovide"
    ];
    launcher = [
      "<Super>space"
      "vicinae toggle"
    ];
    file-manager = [
      "<Control><Super>Return"
      "nautilus"
    ];
    decrease-brightness = [
      "<Super>minus"
      "ddcutil setvcp 10 - 10"
    ];
    increase-brightness = [
      "<Super>equal"
      "ddcutil setvcp 10 + 10"
    ];
    external-keyboard-led = [
      "Pause"
      "${path.dir-bin}/scroll-lock-led"
    ];
    display-settings = [
      "<Super>d"
      "gnome-control-center display"
    ];
  };
in
{
  builtin.wm = wm;
  custom = custom;
}
