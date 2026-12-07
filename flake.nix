{
  description = "Cardinal Dev Env";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      rust-overlay,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ rust-overlay.overlays.default ];
        };
        rust = pkgs.rust-bin.stable.latest.default.override {
          extensions = [
            "rust-src"
            "rust-analyzer"
          ];
        };
        libs = with pkgs; [
          webkitgtk_4_1
          gtk3
          libsoup_3
          glib
          cairo
          pango
          gdk-pixbuf
          atk
          librsvg
          openssl
          libayatana-appindicator
        ];
      in
      {
        devShells.default = pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            pkg-config
            wrapGAppsHook3
          ];
          buildInputs = libs;
          packages = with pkgs; [
            rust
            cargo-tauri
            nodejs
          ];

          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath libs;
          XDG_DATA_DIRS = "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}:${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}";
        };

        packages.default = pkgs.rustPlatform.buildRustPackage {
          pname = "cardinal";
          version = "0.1.0";
          src = ./.;

          cargoRoot = "src-tauri";
          buildAndTestSubdir = "src-tauri";
          cargoLock.lockFile = ./src-tauri/Cargo.lock;

          npmDeps = pkgs.fetchNpmDeps {
            src = ./.;
            hash = "sha256-wLrPh6XyMUr5a0FFdICAgJlejGpI2dxfwMaK2IQgcvs="; # build once, replace with the hash from the error
          };

          nativeBuildInputs = with pkgs; [
            cargo-tauri.hook
            nodejs
            npmHooks.npmConfigHook
            pkg-config
            wrapGAppsHook4
          ];

          buildInputs = with pkgs; [
            webkitgtk_4_1
            openssl
            glib-networking 
            libayatana-appindicator
          ];

          meta.mainProgram = "cardinal";
        };
      }
    );
}
