# hello-nix-raco

Small mixed-language example project with:

- a Racket package under `hello-nix-raco/`
- a C++26 shared library under `cpp/`
- a Rust cdylib shared library under `rust/`
- Nix derivations for each build target

## Build with Nix

Build everything (C++, Rust, Racket):

```sh
nix build
```

`nix build` resolves to the Racket derivation, which depends on the C++ and Rust derivations. The wrapper executable is at `result/bin/hello-nix-raco`.

Build individual targets:

```sh
nix build .#cpp     # C++ shared library
nix build .#rust    # Rust shared library
nix build .#racket  # Racket package (default)
```

### Copy native libraries for non-Nix use

After building, copy the shared libraries into the Racket package's `native-libs/` directory:

```sh
nix run .#copy-native-libs
```

This builds the C++ and Rust libraries (if not cached) and copies the `.dylib`/`.so` files into `hello-nix-raco/native-libs/`. Once populated, `raco setup` and `raco test` work without Nix.

## Nix Development Shell

```sh
nix develop
```

The shell installs pinned Racket dependencies into `.racket-user/` on first entry, links the local package, and sets up the C++ and Rust library paths. It also provides cmake, ninja, cargo, rustc, and the `fmt`/`review`/`resyntax` tooling packages.

```sh
raco test hello-nix-raco/    # run tests
racket -l hello-nix-raco     # run entry point
```

## Build without Nix

Requires: cmake, ninja (or make), a C++26 compiler, Rust toolchain, and Racket.

### 1. Build the C++ library

```sh
cmake -S cpp -B build/cpp -G Ninja -DBUILD_TESTING=ON
cmake --build build/cpp
ctest --test-dir build/cpp --output-on-failure
```

### 2. Build the Rust library

```sh
cd rust && cargo build --release && cd ..
```

### 3. Copy native libraries

```sh
mkdir -p hello-nix-raco/native-libs
cp build/cpp/libhello_shared.* hello-nix-raco/native-libs/
cp rust/target/release/libhello_rust.* hello-nix-raco/native-libs/
```

### 4. Install and test the Racket package

```sh
raco pkg install --name hello-nix-raco ./hello-nix-raco
raco test hello-nix-raco/
racket -l hello-nix-raco
```

## Package distribution (pkgs.racket-lang.org)

Racket's package server points to a git repo. When a user runs `raco pkg install`, Racket clones the repo and runs `raco setup` on their machine -- there is no server-side build. This means native libraries must be present in the repo at clone time.

For single-platform distribution, commit the built `.dylib`/`.so` files in `hello-nix-raco/native-libs/`. For multi-platform support, use platform-specific subdirectories (e.g., `native-libs/aarch64-macosx/`, `native-libs/x86_64-linux/`) and select the right one in the FFI loader at runtime.
