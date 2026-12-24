{ pkgs, utils, ... }:
let
  inherit (utils)
    make-python-pypi-pkg
    make-desktop-item
    with-python-pkgs
    make-derivation
    fetch-github
    ;
  rispy = make-python-pypi-pkg "rispy" "0.10.0" {
    pyproject = true;
    hash = "sha256-C4FbZo/MmT5PVAZw/TcJBXbs+8WKV+Larmd3QkHpHIQ=";
    build-system = [ pkgs.python3Packages.flit-core ];
    check = false;
  };
  qualcoder-desktop-item = make-desktop-item "qualcoder" {
    Name = "QualCoder";
    GenericName = "Qualitative Data Analysis";
    Comment = "Analyze text, images, audio, and video qualitative data";
    Exec = "qualcoder";
    Icon = "qualcoder";
    Terminal = false;
    Categories = [
      "Office"
      "Science"
      "Education"
    ];
    StartupWMClass = "qualcoder";
  };
  qualcoder-python = with-python-pkgs (ps: [
    rispy
    (with ps; [
      pyqt6
      qtawesome
      python-vlc
      matplotlib
      pandas
      openpyxl
      odfpy
      pillow
      ply
      pdfminer-six
      pymupdf
      ebooklib
      striprtf
      diff-match-patch
      charset-normalizer
      emoji
      markdown-it-py
      networkx
      wordcloud
      requests
      six
      pyyaml
      json-repair
      pylatexenc
      mcp
      uvicorn
      scipy
      scikit-learn
      plotly
      kaleido
      langchain
      langchain-core
      langchain-openai
      langchain-text-splitters
      jsonschema
      json-repair
      biopython
    ])
  ]);
  qualcoder-commit = "ac0080bbdff61647490a26c13e50235184256ca3";
  qualcoder-pkg = make-derivation "qualcoder" {
    version = qualcoder-commit;
    src = fetch-github "ccbogel" "QualCoder" {
      commit = qualcoder-commit;
      hash = "sha256-09CjLNi+ATQUpKVis9VJk+RSKIxT8MzcSI4h90CzI8Y=";
    };
    deps = {
      native = [
        pkgs.qt6.wrapQtAppsHook
        pkgs.makeWrapper
        pkgs.copyDesktopItems
      ];
      build = [
        qualcoder-python
        pkgs.vlc
        pkgs.qt6.qtbase
        pkgs.qt6.qtwayland
      ];
    };
    desktop-items = [ qualcoder-desktop-item ];
    dont = {
      build = true;
    };
    phase = {
      install = ''
        runHook preInstall

        mkdir -p $out/share/qualcoder $out/bin $out/share/icons/hicolor/scalable/apps $out/share/pixmaps
        cp -r src/* $out/share/qualcoder/

        if [ -f src/qualcoder/GUI/qualcoder.svg ]; then
          cp src/qualcoder/GUI/qualcoder.svg $out/share/icons/hicolor/scalable/apps/qualcoder.svg
        elif [ -f src/qualcoder/GUI/qualcoder.png ]; then
          cp src/qualcoder/GUI/qualcoder.png $out/share/pixmaps/qualcoder.png
        fi

        makeWrapper ${qualcoder-python}/bin/python3 $out/bin/qualcoder \
          --add-flags "-m qualcoder" \
          --set PYTHONPATH "$out/share/qualcoder" \
          --prefix LD_LIBRARY_PATH : "${
            pkgs.lib.makeLibraryPath [
              pkgs.vlc
              pkgs.qt6.qtbase
            ]
          }" \
          --set VLC_PLUGIN_PATH "${pkgs.vlc}/lib/vlc/plugins"

        runHook postInstall
      '';
    };
    description = "Qualitative data analysis software for text, images, audio, and video";
    homepage = "https://github.com/ccbogel/QualCoder";
    license = pkgs.lib.licenses.lgpl3Plus;
    main-program = "qualcoder";
  };
in
[
  qualcoder-pkg
  pkgs.vlc
]
