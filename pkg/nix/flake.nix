# SPDX-FileCopyrightText: 2024-2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
{
  description = "Daily quote CLI and pure-Rust HTML renderer matching wiserone.com";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        packages.default = pkgs.rustPlatform.buildRustPackage {
          pname = "wiserone";
          version = "0.0.25";

          src = ./../..;

          cargoLock = {
            lockFile = ./../../Cargo.lock;
          };

          postBuild = ''
            cargo run --offline --frozen --example gen_assets -- target/assets
          '';

          postInstall = ''
            install -Dm644 -t $out/share/man/man1 target/assets/man/*.1
            install -Dm644 target/assets/completions/wiserone.bash $out/share/bash-completion/completions/wiserone
            install -Dm644 target/assets/completions/_wiserone $out/share/zsh/site-functions/_wiserone
            install -Dm644 target/assets/completions/wiserone.fish $out/share/fish/vendor_completions.d/wiserone.fish
          '';

          meta = with pkgs.lib; {
            description = "Daily quote CLI and pure-Rust HTML renderer matching wiserone.com";
            homepage = "https://wiserone.com";
            license = with licenses; [ asl20 mit ];
            mainProgram = "wiserone";
            maintainers = [ ];
          };
        };
      });
}
