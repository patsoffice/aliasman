# Run `just` to list recipes. Expects the Nix dev shell (direnv or `nix develop`).

default:
    @just --list

# Update Cargo.lock within existing requirements and bump the pinned nixpkgs
update: update-cargo update-nix

# Update Cargo.lock to the newest semver-compatible versions
update-cargo:
    cargo update

# Bump flake.lock (nixpkgs toolchain, flake-utils, flake-compat)
update-nix:
    nix flake update

# Rewrite Cargo.toml requirements to the newest releases, majors included
upgrade:
    cargo upgrade --incompatible allow
    cargo update

# Show direct dependencies that have newer releases, without changing anything
outdated:
    cargo upgrade --incompatible allow --dry-run

# Check Cargo.lock against RustSec advisories
audit:
    cargo audit

# Run the checks CI runs: fmt, clippy (warnings as errors) and tests
check:
    cargo fmt --all -- --check
    cargo clippy --all-features --all-targets -- -D warnings
    cargo test --all-features
