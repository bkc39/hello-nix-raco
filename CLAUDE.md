# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Proof-of-concept Racket project built entirely with Nix. Demonstrates:
- Nix flake-based build for a Racket package (raco setup in Nix sandbox)
- External Racket dependency management via fetchFromGitHub (threading-lib, pprint-compact)
- Dev shell with pre-installed deps
- Future: C++ subproject (cmake) built as separate Nix derivation for Racket FFI bindings

## Build Commands

```bash
nix build            # Build the package (runs raco setup + raco test)
nix develop          # Enter dev shell (auto-installs deps on first entry)
./result/bin/hello-nix-raco  # Run the built executable
```

Inside `nix develop`:
```bash
raco test hello-nix-raco/           # Run all tests
raco test hello-nix-raco/main.rkt   # Run a single file's tests
racket -l hello-nix-raco            # Run main module
```

To force dep reinstall in dev shell: `rm -rf .racket-user/`

## Architecture

### Nix Build System

- `flake.nix` — Defines `packages.default` (stdenv.mkDerivation with raco) and `devShells.default`
- `nix/deps.nix` — Pinned fetchFromGitHub sources for external Racket deps

The Nix build works by setting `PLTUSERHOME` to a temp directory, then using `raco pkg install --batch --deps fail --no-setup --copy --scope user --name <name>` for each dependency. Dependencies must be installed in topological order (leaf deps first). After all installs, `raco setup --no-docs --pkgs ...` compiles everything. The `--name` flag is critical — without it, raco registers packages under the Nix store hash name instead of the canonical package name.

The dev shell uses `--link` (not `--copy`) for the project package so source edits are reflected immediately.

### Racket Package

- `hello-nix-raco/` — Single-collection Racket package
  - `info.rkt` — Package metadata, deps declaration
  - `main.rkt` — Entry point with `module+ main` and `module+ test`
  - `private/` — Internal modules (utils.rkt uses threading, format.rkt uses pprint-compact)

Tests live in `module+ test` submodules within each `.rkt` file (standard Racket convention).

### Adding a New Racket Dependency

1. Add the fetchFromGitHub entry in `nix/deps.nix` (use `nix-prefetch-url --unpack` for the hash)
2. Add a `raco pkg install` line in both the buildPhase and devShell shellHook in `flake.nix` (before any packages that depend on it)
3. Add the dep name to `hello-nix-raco/info.rkt` `deps` list
4. Delete `.racket-user/` to force reinstall in dev shell

### C++ Subproject (Planned)

`cpp/CMakeLists.txt` is a skeleton for a future CMake-based C++ shared library. The plan is to build it as a separate Nix derivation and pass the output path to the Racket build for `ffi-lib` bindings.
