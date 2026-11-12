{
  description = "niri-config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    hal-src = {
      url = "github:emsec/hal";
      flake = false;
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    hal-src,
    ...
  }: let
    system = "x86_64-linux";

    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [
      ];
    };

    name = "hal-hardware-analyzer";
    desktopEntry = pkgs.makeDesktopItem {
      name = name;
      desktopName = "HAL";
      exec = "hal -g";
      comment = "Comprehensive reverse engineering and manipulation framework for gate-level netlists";
      categories = [ "Development" "Science" ];
    };

    inherit (pkgs) stdenv lib nix-update-script;

    in {
    packages.${system} = {
      default = stdenv.mkDerivation (finalAttrs: {
        version = "unstable";
        pname = name;

        src = hal-src;

        # make sure bundled dependencies don't get in the way - install also otherwise
        # copies them in full to the output, bloating the package
        postPatch = ''
          shopt -s extglob
          rm -rf deps/!(abc|sanitizers-cmake|subprocess)/*
          shopt -u extglob
          # https://github.com/emsec/hal/issues/602
          sed -i 1i'#include <algorithm>' include/hal_core/utilities/utils.h
        '';

        nativeBuildInputs = with pkgs; [
          cmake
          ninja
          pkg-config
          qt6.wrapQtAppsHook 
        ];
        buildInputs = with pkgs; [
          #libsForQt5.qtbase
          #libsForQt5.qtsvg
          qt6.qtbase
          qt6.qtsvg
          boost
          rapidjson
          igraph
          nlohmann_json
          spdlog
          graphviz
          verilator
          z3
          qt6Packages.quazip
        ]
        ++ (with pkgs.python3Packages; [
          python
          pybind11
        ])
        ++ lib.optional stdenv.cc.isClang llvmPackages.openmp;

        cmakeFlags = [
          "-DHAL_VERSION_RETURN=${finalAttrs.version}"
          "-DHAL_VERSION_MAJOR=0"
          "-DHAL_VERSION_MINOR=0"
          "-DHAL_VERSION_PATCH=0"
          "-DHAL_VERSION_TWEAK=0"
          "-DHAL_VERSION_ADDITIONAL_COMMITS=0"
          "-DHAL_VERSION_DIRTY=false"
          "-DHAL_VERSION_BROKEN=false"
          "-DENABLE_INSTALL_LDCONFIG=off"
          "-DUSE_VENDORED_PYBIND11=off"
          "-DUSE_VENDORED_SPDLOG=off"
          "-DUSE_VENDORED_QUAZIP=off"
          "-DUSE_VENDORED_IGRAPH=off"
          "-DUSE_VENDORED_NLOHMANN_JSON=off"
          "-DBUILD_ALL_PLUGINS=on"
        ];
        # needed for macos build - this is why we use wrapQtAppsHook instead of
        # the qt mkDerivation - the latter forcibly overrides this.
        cmakeBuildType = "MinSizeRel";

        # https://github.com/emsec/hal/issues/598
        env = lib.optionalAttrs stdenv.hostPlatform.isAarch64 {
          NIX_CFLAGS_COMPILE = "-flax-vector-conversions";
        };

        # some plugins depend on other plugins and need to be able to load them
        postFixup = lib.optionalString stdenv.hostPlatform.isLinux ''
          find $out/lib/hal_plugins -name '*.so*' | while read -r f ; do
            patchelf --set-rpath "$(patchelf --print-rpath "$f"):$out/lib/hal_plugins" "$f"
          done
        '';

        postInstall = ''
          mkdir -p $out/share/applications
          cp ${desktopEntry}/share/applications/*.desktop $out/share/applications/
        '';

        passthru.updateScript = nix-update-script { };

        meta = {
          changelog = "https://github.com/emsec/hal/blob/${finalAttrs.src.rev}/CHANGELOG.md";
          description = "Comprehensive reverse engineering and manipulation framework for gate-level netlists";
          mainProgram = "hal";
          homepage = "https://github.com/emsec/hal";
          license = lib.licenses.mit;
          platforms = lib.platforms.unix;
          maintainers = with lib.maintainers; [
            ris
          ];
        };
      });
    };
  };
}
