---
name: nix-ecosystem
description: Use when writing Nix expressions, flakes, Home Manager or nix-darwin modules, or nixpkgs packages, and when judging Nix checks.
metadata:
  version: "4.0.0"
---

## Flake sources and checks

A path-like flake reference inside a Git checkout reads the Git index and excludes untracked files. Check a new file with `git ls-files --error-unmatch <path>`, or pass `path:` when the filesystem tree is intended; a non-colocated jj workspace may not be a Git checkout. A passing `nix flake check` covers the flake's output checks, not arbitrary module options or activation, and a Darwin system needs its own build or evaluation. Multiple lock nodes alone do not establish a defect: a flake consumed as an overlay or module may not use its own nixpkgs input.

## Modules and packaging

NixOS, nix-darwin, and Home Manager have distinct option sets even under the same path name; trace a module through its importer first. Pass import-time arguments with `specialArgs` (`nixosSystem`) or `extraSpecialArgs` (standalone `homeManagerConfiguration`), never a value computed from the final configuration, which recurses infinitely. A Home Manager file sourced from the store is read-only.

Read builders and hashes at the project's pinned nixpkgs revision. Overriding a Rust version needs `cargoDeps` rebuilt, not only `cargoHash`; `fetchCargoVendor` needs the matching source and hash. For pnpm, set `fetcherVersion` and regenerate the hash when it changes. Derive a local package's version from a manifest in its source; a fetched source cannot supply the version that selects it. For a specific Darwin SDK, add `apple-sdk_NN` to `buildInputs`.

Reading a derivation output during evaluation is import-from-derivation and needs a builder for that platform; diagnose with `nix eval --option allow-import-from-derivation false <flake>#<attribute>`. Execute a multicall binary through the path and basename you selected, not its symlink target: it may dispatch on the invoked name.

## Secrets and activation

Store contents are readable by local users and travel in closures, so keep plaintext secrets out of source and generated files and read them from runtime paths. List a closure with `nix-store -q --requisites <outPath>`; filenames alone do not prove secret bytes are absent.

In Home Manager activation, put side effects after `writeBoundary` and honor `DRY_RUN` through its `run` helper. Root activation writing under user-controlled directories crosses a trust boundary: apply the trust-boundaries skill's "Time-of-check to time-of-use", use descriptor-relative access instead of path-based `mkdir -p`, `chmod`, `chown`, or `install`, and do not pass the original path to a subprocess, which resolves it again. On macOS `/var`, `/tmp`, and `/etc` are aliases into `/private`, so blanket `O_NOFOLLOW` rejects valid paths: canonicalize only those aliases and traverse everything else strictly.

## Platforms and deployment

Check the requested platform and configured builder before diagnosing a Linux derivation on Darwin; do not declare Linux build capability only to obtain a substitute, and check `preferLocalBuild` and `allowSubstitutes` on the derivation. A Home Manager launchd job gets its variables from `config.EnvironmentVariables`, not from the login shell. Replace a GC root by creating the new symlink under a temporary name and renaming it over the old one. Before retrying an interrupted deployment, inspect the target's activation state and running process; a lock file's presence does not prove the lock is held.
