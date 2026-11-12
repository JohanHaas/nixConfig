{
  config,
  pkgs,
  inputs,
  ...
}: 
let
  python-with-pkgs = pkgs.python3.withPackages (ps: with ps; [
    black
    pyyaml
    sympy
    sortedcontainers
    scipy
    psutil
    mpmath
    galois
    numpy
    hypothesis
    pytest
    numba
  ]);
in
{
  imports = [
    ../modules/userImports/johan_fw13.nix
  ];

  home.username = "johan";
  home.homeDirectory = "/home/johan";

  home.stateVersion = "25.05";

  home.packages = with pkgs; [
    anki
    eog
    discord
    spotify
    wasistlos
    pavucontrol
    usbutils
    pdfpc
    bitwarden-desktop

    maven
    javaPackages.compiler.openjdk25
    #javaPackages.compiler.openjdk21
    nodejs
    spring-boot-cli

    claude-code

    protonvpn-gui
    signal-desktop

    zulip
    gnumake
    gcc
  
    digital
  
    paraview

    python3Packages.pyyaml

    neural-amp-modeler-lv2
    ardour

    python-with-pkgs
    pylint
    pre-commit

    ripgrep

    tor-browser

    go
    
    opam
    gmp
    pkg-config

    saber

    arduino-ide

    sops

    wireguard-tools

    zoom-us

    inkscape

    inputs.HAL.packages.x86_64-linux.default

    libreoffice 
  ];

  home.sessionVariables = {
  };

  programs.vscode = {
    enable = true;
    package = pkgs.vscodium;
    profiles.default.extensions = with pkgs.vscode-extensions; [
      dracula-theme.theme-dracula
      vscodevim.vim
      yzhang.markdown-all-in-one
      anthropic.claude-code
    ];
  };

  programs.ssh = {
    enable = true;

    matchBlocks = {
      "github.com" = {
        hostname = "github.com";
        user = "git";
        identitiesOnly = true;
        identityFile = toString (pkgs.writeText "github-key.pub"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEGBgJmEUO5/TeX43i1UO1X3sKFe7AabJJcnIvkdXYyO\n");
      };

      "gateway" = {
        hostname = "100.64.0.2";
        user = "admin";
      };

      "gle.mpi-sp.org" = {
        port = 2222;
        user = "git";
        identitiesOnly = true;
        identityFile = toString (pkgs.writeText "mpi-key.pub"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAMGMnQdMdfgSUV6G3yrjhE8DGDqBuaTUUrzqvA48iSf\n");
      };
      "homelab" = {
        hostname = "100.64.0.1";
        user = "admin";
      };
      "docs" = {
        user="johan.haas";
        hostname = "10.100.1.149";
        identitiesOnly = true;
        identityFile = toString (pkgs.writeText "mpi-key.pub"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIChmhKmKA50RPFOKpOBLm+3MjBeQnWcqes5QaC867IEr\n");
      };

      "celab.mpi-sp.org" = {
        port = 2222;
        user = "johan.haas";
        identitiesOnly = true;
        identityFile = toString (pkgs.writeText "mpi-key.pub"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGSgzkKOm2zQXgUT5dE9SmKGBbgcWI6K6qnCggQ09wjw\n");
      };

      "mpi-x86" = {
        hostname = "10.83.0.62";
        user = "root";
        extraOptions = {
          ProxyJump = "celab.mpi-sp.org";
        };
        identitiesOnly = true;
        identityFile = toString (pkgs.writeText "mpi-key.pub"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGSgzkKOm2zQXgUT5dE9SmKGBbgcWI6K6qnCggQ09wjw\n");
      };

      "gitlab.ruhr-uni-bochum.de" = {
        hostname = "gitlab.ruhr-uni-bochum.de";
        identityFile = "~/.ssh/gitlabRUB";
      };
    };
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
