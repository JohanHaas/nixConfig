{
  config,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    ../modules/userImports/johan_fedora.nix
  ];

  targets.genericLinux.enable = true;

  home.username = "Johan";
  home.homeDirectory = "/home/Johan";

  home.stateVersion = "25.05";

  home.packages = with pkgs; [
];

  home.sessionVariables = {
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
