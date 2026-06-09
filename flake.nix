{
  description = "Pure Nix Appium & Android Emulation (WSL)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
            android_sdk.accept_license = true;
          };
        };

        # Fetch local Nixpkgs clone
        nixpkgs-local = builtins.fetchGit {
          url = "/home/tomasxs/Projects/nixpkgs/";
          ref = "pkgs/appiumv2";
        };

        pkgs-local = import nixpkgs-local {
          inherit system;
          config.allowUnfree = true;
        };

        # Android Emulator Configuration
        androidComposition = pkgs.androidenv.composeAndroidPackages {
          cmdLineToolsVersion = "11.0";
          toolsVersion = "26.1.1";
          platformToolsVersion = "35.0.2";
          buildToolsVersions = [ "34.0.0" ];
          includeEmulator = true;
          emulatorVersion = "34.2.16";
          platformVersions = [ "34" ];
          includeSources = false;
          includeSystemImages = true;
          systemImageTypes = [ "google_apis_playstore" ];
          abiVersions = [ "x86_64" ];
        };

        androidSdk = androidComposition.androidsdk;

        pythonEnv = pkgs.python3.withPackages (
          ps: with ps; [
            appium-python-client
          ]
        );

      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            androidSdk
            pythonEnv
            pkgs-local.appium
          ];

          shellHook = ''
            export ANDROID_HOME="${androidSdk}/libexec/android-sdk"
            export PATH="$ANDROID_HOME/emulator:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
            export JAVA_HOME="${pkgs.jdk17.home}"

            echo "Android SDK & Emulator ready."
            echo "Pure Nix Appium Environment Ready!"
            echo "Python Appium client ready."
            echo ""
            echo "--- Quick Start ---"
            echo "1. Boot your headless emulator:"
            echo "   emulator -avd test_device -no-boot-anim -gpu swiftshader_indirect &"
            echo "2. Start the Appium server directly:"
            echo "   appium"
          '';
        };
      }
    );
}
