{ pkgs, ... }:
{
  fonts = {
    enableDefaultPackages = true;
    fontconfig = {
      enable = true;
      antialias = true;
      subpixel = {
        rgba = "rgb";
        lcdfilter = "default";
      };
      hinting = {
        enable = true;
        style = "full";
        autohint = true;
      };
      defaultFonts = {
        monospace = [
          "UbuntuMono Nerd Font"
          "UbuntuMono Nerd Font"
          "Hack Nerd Font"
          "LiberationMono Nerd Font"
          "Unifont"
          "Inconsolata"
        ];
      };
    };
    packages =
      (with pkgs; [
        cantarell-fonts # GNOME default font
        dejavu_fonts
        font-awesome
        inconsolata
        inconsolata-lgc

      ])
      ++ (with pkgs.nerd-fonts; [
        hack
        liberation
        ubuntu
        zed-mono
        hasklug
        cousine
        lilex
        monaspace
        geist-mono
        roboto-mono
        symbols-only
        iosevka-term
      ]);
  };
}
