{
  description = "Aliasman — email alias management with pluggable storage and email providers";

  inputs = {
    # Tracks the nixos-unstable branch rather than a fixed rev. The exact commit
    # is still pinned — in flake.lock — so builds stay reproducible; the branch
    # is what lets `nix flake update` actually move the toolchain forward.
    # Bump with: nix flake update
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    flake-compat = {
      url = "github:edolstra/flake-compat";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs { inherit system; };
        isLinux = pkgs.stdenv.hostPlatform.isLinux;
        # native-tls (pulled in by the Rackspace email client's HTTP stack)
        # links OpenSSL on Linux. On macOS it uses Security.framework instead,
        # so OpenSSL is only needed here on Linux.
        linuxPkgs = pkgs.lib.optionals isLinux [
          pkgs.openssl
        ];
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            pkgs.cargo
            pkgs.rustc
            pkgs.clippy
            pkgs.rustfmt
            # Finds OpenSSL for openssl-sys on Linux.
            pkgs.pkg-config
            # aws-lc-sys (the AWS SDK's rustls crypto backend) builds its C
            # library with cmake. libsqlite3-sys compiles the bundled SQLite
            # that sqlx's `sqlite` feature enables, using the stdenv C compiler.
            pkgs.cmake
            # RustSec advisory check over Cargo.lock: `cargo audit`. Worth
            # running since the tree talks to S3, Postgres and the Rackspace API
            # and stores credentials.
            pkgs.cargo-audit
            # `cargo upgrade`: rewrites Cargo.toml requirements to the newest
            # releases, majors included (`just upgrade`). `cargo update` alone
            # only moves Cargo.lock within the existing requirements.
            pkgs.cargo-edit
            # Task runner for the justfile (dependency updates, checks).
            pkgs.just
            # Reads `br ... --json` output when triaging beads issues.
            pkgs.jq
          ] ++ linuxPkgs;
        };
      });
}
