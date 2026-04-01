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

          rust = pkgs.rustPlatform.buildRustPackage {
            pname = "hello-nix-raco-rust";
            inherit version;
            src = ./rust;
            cargoLock.lockFile = ./rust/Cargo.lock;

            doCheck = true;

            # cargo install doesn't support cdylib crates, so install manually
            # buildRustPackage uses --target, so the output is under target/<triple>/release/
            installPhase = let ext = pkgs.stdenv.hostPlatform.extensions.sharedLibrary; in ''
              runHook preInstall
              mkdir -p $out/lib
              find target -name "libhello_rust${ext}" -exec cp {} $out/lib/ \;
              runHook postInstall
            '';
          };

          racket = pkgs.stdenv.mkDerivation {
            pname = "hello-nix-raco";
            inherit version;
            src = ./.;

            nativeBuildInputs = [ pkgs.racket pkgs.makeWrapper ];
            buildInputs = [ cpp rust ];

            buildPhase = ''
              runHook preBuild

              export PLTUSERHOME=$TMPDIR/racket-home
              export HELLO_NIX_NATIVE_LIB_PATH=${cpp}
              export HELLO_NIX_RUST_LIB_PATH=${rust}
              mkdir -p $PLTUSERHOME

              # Pre-populate native-libs/ in the writable source copy
              # so define-runtime-path can find them during testing
              mkdir -p ./hello-nix-raco/native-libs
              cp ${cpp}/lib/libhello_shared.* ./hello-nix-raco/native-libs/
              cp ${rust}/lib/libhello_rust.* ./hello-nix-raco/native-libs/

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
              raco test ./hello-nix-raco/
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
          copy-native-libs = pkgs.writeShellApplication {
            name = "copy-native-libs";
            text = ''
              DEST="$(pwd)/hello-nix-raco/native-libs"
              mkdir -p "$DEST"
              cp -v ${cpp}/lib/libhello_shared.* "$DEST/"
              cp -v ${rust}/lib/libhello_rust.* "$DEST/"
              echo "Native libraries copied to $DEST"
              ls -la "$DEST"
            '';
          };
        in
        {
          default = racket;
          inherit cpp rust racket copy-native-libs;
        });

      apps = forAllSystems (system: {
        copy-native-libs = {
          type = "app";
          program = "${self.packages.${system}.copy-native-libs}/bin/copy-native-libs";
        };
      });

      checks = forAllSystems (system: {
        inherit (self.packages.${system}) cpp rust racket;
      });

      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          deps = import ./nix/deps.nix { inherit pkgs; };
          cpp = self.packages.${system}.cpp;
          rust = self.packages.${system}.rust;
        in
        {
          default = pkgs.mkShell {
            buildInputs = [
              pkgs.cmake
              pkgs.gtest
              pkgs.ninja
              pkgs.racket
              pkgs.rustc
              pkgs.cargo
              pkgs.stdenv.cc
            ];

            shellHook = ''
              export HELLO_NIX_NATIVE_LIB_PATH="${cpp}"
              export HELLO_NIX_RUST_LIB_PATH="${rust}"
              export PLTUSERHOME="$PWD/.racket-user"
              deps_stamp="$PLTUSERHOME/.deps-installed-v3"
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
