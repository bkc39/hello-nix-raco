{
  description = "Hello Nix Raco - Proof of concept Racket + Nix project";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
      version = "0.1.0";
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          deps = import ./nix/deps.nix { inherit pkgs; };
          cpp = pkgs.stdenv.mkDerivation {
            pname = "hello-nix-raco-cpp";
            inherit version;
            src = ./cpp;

            nativeBuildInputs = [
              pkgs.cmake
              pkgs.ninja
            ];

            buildInputs = [
              pkgs.gtest
            ];

            cmakeFlags = [
              "-DBUILD_TESTING=ON"
              "-DCMAKE_CXX_STANDARD=26"
            ];

            doCheck = true;
            checkPhase = ''
              runHook preCheck
              ctest --output-on-failure
              runHook postCheck
            '';
          };

          racket = pkgs.stdenv.mkDerivation {
            pname = "hello-nix-raco";
            inherit version;
            src = ./.;

            nativeBuildInputs = [ pkgs.racket pkgs.makeWrapper ];

            buildPhase = ''
              runHook preBuild

              export PLTUSERHOME=$TMPDIR/racket-home
              mkdir -p $PLTUSERHOME

              # Install external dependencies (order: leaf deps first)
              # --name ensures the package is registered under its canonical name
              # --deps fail prevents network catalog lookups in the sandbox
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name pprint-compact ${deps.pprint-compact}
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name threading-lib ${deps.threading}/threading-lib
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name pretty-expressive ${deps.pretty-expressive}
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name fmt ${deps.fmt}
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name review ${deps.review}
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name fancy-app ${deps.fancy-app}
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name guard ${deps.guard}
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name rebellion ${deps.rebellion}
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name br-parser-tools-lib ${deps.br-parser-tools}/br-parser-tools-lib
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name brag-lib ${deps.brag}/brag-lib
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name resyntax ${deps.resyntax}

              # Install our package
              raco pkg install --batch --deps fail --no-setup --copy --scope user \
                --name hello-nix-raco ./hello-nix-raco

              # Compile all packages
              raco setup --no-docs --pkgs \
                pprint-compact threading-lib \
                pretty-expressive fmt review fancy-app guard rebellion \
                br-parser-tools-lib brag-lib resyntax \
                hello-nix-raco

              runHook postBuild
            '';

            doCheck = true;
            checkPhase = ''
              runHook preCheck
              raco test $src/hello-nix-raco/
              runHook postCheck
            '';

            installPhase = ''
              runHook preInstall

              mkdir -p $out/share $out/bin

              # Copy the entire user-scope directory tree (preserves pkgs.rktd, links.rktd, etc.)
              cp -r $PLTUSERHOME $out/share/racket-home

              # Create wrapper script
              makeWrapper ${pkgs.racket}/bin/racket $out/bin/hello-nix-raco \
                --set PLTUSERHOME $out/share/racket-home \
                --add-flags "-l hello-nix-raco"

              runHook postInstall
            '';
          };
        in
        {
          default = racket;
          inherit cpp racket;
        });

      checks = forAllSystems (system: {
        inherit (self.packages.${system}) cpp racket;
      });

      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          deps = import ./nix/deps.nix { inherit pkgs; };
        in
        {
          default = pkgs.mkShell {
            buildInputs = [
              pkgs.cmake
              pkgs.gtest
              pkgs.ninja
              pkgs.racket
              pkgs.stdenv.cc
            ];

            shellHook = ''
              export PLTUSERHOME="$PWD/.racket-user"
              deps_stamp="$PLTUSERHOME/.deps-installed-v2"
              if [ ! -f "$deps_stamp" ]; then
                echo "Installing Racket dependencies..."
                mkdir -p "$PLTUSERHOME"
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name pprint-compact ${deps.pprint-compact}
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name threading-lib ${deps.threading}/threading-lib
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name pretty-expressive ${deps.pretty-expressive}
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name fmt ${deps.fmt}
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name review ${deps.review}
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name fancy-app ${deps.fancy-app}
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name guard ${deps.guard}
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name rebellion ${deps.rebellion}
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name br-parser-tools-lib ${deps.br-parser-tools}/br-parser-tools-lib
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name brag-lib ${deps.brag}/brag-lib
                raco pkg install --batch --deps fail --no-setup --copy --scope user --skip-installed \
                  --name resyntax ${deps.resyntax}
                raco pkg install --batch --auto --no-setup --link --scope user --skip-installed \
                  --name hello-nix-raco "$PWD/hello-nix-raco"
                raco setup --no-docs --pkgs \
                  pprint-compact threading-lib \
                  pretty-expressive fmt review fancy-app guard rebellion \
                  br-parser-tools-lib brag-lib resyntax \
                  hello-nix-raco
                touch "$deps_stamp"
                echo "Done! Run 'raco test hello-nix-raco/' to test."
              fi
            '';
          };
        });
    };
}
