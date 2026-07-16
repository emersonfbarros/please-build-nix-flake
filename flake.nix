{
  description = "A Nix flake for the Please build tool";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      eachSupportedSystem = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = eachSupportedSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};

          mkPlease =
            {
              version,
              hash,
              vendorHash,
            }:
            pkgs.buildGoModule {
              pname = "please";
              inherit version vendorHash;

              src = pkgs.fetchFromGitHub {
                owner = "thought-machine";
                repo = "please";
                rev = "v${version}";
                inherit hash;
              };

              subPackages = [ "src" ];

              ldflags = [
                "-s"
                "-w"
                "-X github.com/thought-machine/please/src/version.PleaseVersion=${version}"
              ];

              postInstall = ''
                mv $out/bin/src $out/bin/plz
              '';

              meta = {
                mainProgram = "plz";
                description = "High-performance extensible build system";
                homepage = "https://please.build";
              };

              doCheck = false;
            };
        in
        rec {
          please_17_29_1 = mkPlease {
            version = "17.29.1";
            hash = "sha256-R/hdw4FWUKu/y6labpYB+qhH3aDevWiALOH/aCqakZA=";
            vendorHash = "sha256-p/jB18S6phMaLH2Ywg1wghKzCJQL+c1xYRfWR+wXwNU=";
          };

          please_17_28_0 = mkPlease {
            version = "17.28.0";
            hash = "sha256-rsQpYBgQ/lh0patPxJ1Frb5XZ07IOul6IehFM2KHa+0=";
            vendorHash = "sha256-p/jB18S6phMaLH2Ywg1wghKzCJQL+c1xYRfWR+wXwNU=";
          };

          please_17_18_0 = mkPlease {
            version = "17.18.0";
            hash = "sha256-3wuxKcb8r6aN8q/CKokxqyCPnU6tRPHtNFNLnAw7tQk=";
            vendorHash = "sha256-4bsm2vH/NCkuo6dM0B7Qf/v3hiLW8xvM9r17ThANf+I=";
          };

          default = please_17_29_1;
        }
      );
    };
}
