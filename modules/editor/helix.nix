{
  lib,
  pkgs,
  config,
  ...
}:

let
  hx = pkgs.flakePkgs.helix;

  # On Linux, tree-sitter grammars/plugins built outside Nix need libstdc++.
  wrapped = pkgs.runCommand "helix-wrapped" { nativeBuildInputs = [ pkgs.makeWrapper ]; } ''
    mkdir -p $out
    cp -rs ${hx}/. $out/
    chmod -R u+w $out/bin
    wrapProgram $out/bin/hx \
      --suffix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ]}
  '';
in
{
  programs.helix = {
    enable = true;
    defaultEditor = true;
    package = if pkgs.stdenv.isLinux then wrapped else hx;

    settings = {
      editor = {
        line-number = "relative";
        mouse = false;
        true-color = true;
        cursorline = true;
        auto-format = true;
        end-of-line-diagnostics = "hint";
        rainbow-brackets = true;
        insert-final-newline = true;
        lsp = {
          auto-document-highlight = true;
          goto-reference-include-declaration = false;
          display-inlay-hints = true;
          inlay-hints-length-limit = 25;
        };
        smart-tab.enable = false;
        inline-diagnostics.cursor-line = "hint";
        cursor-shape = {
          insert = "bar";
          normal = "block";
          select = "underline";
        };
        statusline.left = [
          "mode"
          "spinner"
          "version-control"
          "file-name"
        ];
      }
      # Linux desktop: wayland. Headless: OSC52 so yanks reach the local
      # clipboard over SSH. macOS: auto-detected pasteboard.
      // lib.optionalAttrs pkgs.stdenv.isLinux {
        clipboard-provider = if config.dotfiles.gui then "wayland" else "termcode";
      };

      keys.normal = {
        "A-y" = "yank_joined";
        space.B = ":echo %sh{git blame -L %{cursor_line},+1 %{buffer_name}}";
      };
    };
    extraPackages = with pkgs; [
      nil
      nixfmt
    ];
  };
}
