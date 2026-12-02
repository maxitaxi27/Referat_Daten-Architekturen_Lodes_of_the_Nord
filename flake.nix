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
        packages.default = pkgs.stdenvNoCC.mkDerivation {
          pname = "db-paper";
          version = "0.1.0";
          src = self;
          nativeBuildInputs = [ tex ];
          buildPhase = ''
            export HOME=$(mktemp -d)
            pdflatex -interaction=nonstopmode main.tex
            biber main
            pdflatex -interaction=nonstopmode main.tex
            pdflatex -interaction=nonstopmode main.tex
          '';
          installPhase = ''
            install -Dm644 main.pdf $out/main.pdf
          '';
        };

        devShells.default = pkgs.mkShell {
          packages = [ tex ];
        };
      });
}
