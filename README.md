# hello-nix-raco

Small mixed-language example project with:

- a Racket package under `hello-nix-raco/`
- a C++26 shared library under `cpp/`
- Nix derivations for each build target

## Build with Nix

Build the C++ derivation:

```sh
nix build .#cpp
```

The shared library will be installed under `result/lib/` along with the public header and exported CMake target files.

Build the Racket derivation:

```sh
nix build .#racket
```

That produces the wrapper executable at `result/bin/hello-nix-raco`.

Build the default package:

```sh
nix build
```

`nix build` currently resolves to the Racket derivation.

## Local C++ Build

Enter the development shell:

```sh
nix develop
```

Configure, build, and run the native test suite:

```sh
cmake -S cpp -B build/cpp -G Ninja -DBUILD_TESTING=ON
cmake --build build/cpp
ctest --test-dir build/cpp --output-on-failure
```

## Local Racket Build And Test

Enter the development shell:

```sh
nix develop
```

The shell installs the pinned Racket dependencies into `.racket-user/` on first entry and links the local package.
It also installs the `fmt`, `review`, and `resyntax` tooling packages; `syntax/parse` is already available through Racket's `base` package.

Run the test suite:

```sh
raco test hello-nix-raco/
```

Run the package entry point:

```sh
racket -l hello-nix-raco
```
