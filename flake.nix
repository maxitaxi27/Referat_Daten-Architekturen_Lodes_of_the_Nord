{
  description = "DHBW Datenbanken-Referat (LaTeX)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # TeX Live with all packages required by config/header.tex
        tex = pkgs.texliveSmall.withPackages (ps: with ps; [
          latexmk
          biber
          biblatex
          biblatex-ieee
          csquotes
          babel-german
          hyphen-german
          koma-script
          scrhack
          lscapeenhanced
          floatbytocbasic
          xstring
          setspace
          setspaceenhanced
          psnfss
          helvetic
          cm-super
          todonotes
          caption
          pgf
          tools
          booktabs
          pdfpages
          eso-pic
          float
          xcolor
          acronym
          relsize
          bigfoot
          amsfonts
          amsmath
          fancyvrb
          xurl
          pdflscape
          enumitem
          hyperref
          listings
          geometry
          graphics
        ]);
      in
      {
        # `nix run` compiles main.pdf in the current directory
        apps.default = {
          type = "app";
          program = "${pkgs.writeShellApplication {
            name = "build-paper";
            runtimeInputs = [ tex ];
            text = ''
              latexmk -pdf -interaction=nonstopmode main.tex
            '';
          }}/bin/build-paper";
        };

        devShells.default = pkgs.mkShell {
          packages = [ tex ];
        };
      });
}
