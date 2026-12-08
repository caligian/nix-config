{
  pkgs,
  lib,
  mkDerivation,
  rPkgs,
}:
[
  pkgs.gcc
  pkgs.gnumake
  pkgs.unzip
  pkgs.ripgrep
  pkgs.fdfind

  (mkDerivation "rnvim" {
    owner = "R-nvim";
    repo = "R.nvim";
    commit = "c56ebe0f8445e251673981c40ac2d74659ecd6ed";
    hash = "sha256-RWEDjiHOGYULfTvfz8cSdFQREW23xtan9nKfGXD4bJk=";
    submodules = true;
    version = "v1.0.0-test-2";
    requires = with pkgs; [
      rPkgs
      gnumake
      gcc
      tree-sitter
      python313
    ];
    deps = [ rPkgs ];
    build = false;
    desc = "R plugin for Neovim with pre-built nvimcom and rout parser";
    homepage = "https://github.com/R-nvim/R.nvim";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.unix;
    patch = ''
      runHook prePatch
      python3 - <<'EOF'
      from pathlib import Path

      path = Path("lua/r/server.lua")
      lines = path.read_text().splitlines(keepends=True)

      # These line trigger make command. suppress it because it relies on FHS stuff
      target = "".join(lines[373:392])
      assert 'vim.system(\n        { "make" }' in target, f"Unexpected target lines:\n{target}"

      del lines[373:392]
      path.write_text("".join(lines))
      print("SUCCESS: Removed lines 374-392 (rnvimserver make block) from lua/r/server.lua")
      EOF
    '';
    install = ''
      set -euo pipefail

      runHook preInstall
      pluginDir="$out/share/nvim/site/pack/rnvim/start/R.nvim"
      mkdir -p "$pluginDir" "$out/r-library" "$out/parser" "$out/rnvimserver" "$NIX_BUILD_TOP/rtmp"

      cp -r . "$pluginDir/"

      TMPDIR="$NIX_BUILD_TOP/rtmp" \
      R_LIBS_SITE="$out/r-library" \
      R CMD INSTALL --library="$out/r-library" "$(pwd)/nvimcom"

      if [ -x "$out/r-library/nvimcom/bin/rnvimserver" ]; then
        ln -sf "$out/r-library/nvimcom/bin/rnvimserver" "$out/rnvimserver/rnvimserver"
      fi

      if [ -d tree-sitter-rout ]; then
        tree-sitter build -o "$out/parser/rout.so" tree-sitter-rout
      fi

      runHook postInstall
    '';
  })
]
