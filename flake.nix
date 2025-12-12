# flake.nix
{
  description = "Customizable Zig project with service isolation";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    zig-overlay.url = "github:mitchellh/zig-overlay";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, zig-overlay }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        appName = "zigflake";  # <-- Single variable for application name
      in
      {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            zig-overlay.packages.x86_64-linux."0.15.2"
            zls
            direnv
            gnused
          ];

          shellHook = ''
            export APP_NAME="${appName}"

            export ZIG_GLOBAL_CACHE_DIR="$PWD/.zig-cache"

            # Create required directories
            mkdir -p $ZIG_GLOBAL_CACHE_DIR
            
            export $(grep -v '^#' .env | xargs)
            
            
            # Cleanup on exit
            trap "
              # some cleanup here
            " EXIT
            
          '';
        };

        packages.default = pkgs.stdenv.mkDerivation {
          name = "${appName}";
          src = ./.;

          nativeBuildInputs = [ pkgs.zig ];

          buildPhase = ''
            zig build -Doptimize=ReleaseSafe
          '';

          installPhase = ''
            install -Dm755 zig-out/bin/${appName} -t $out/bin
          '';
        };
      });
}

