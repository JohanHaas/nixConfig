{
  description = "nvim-config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    ...
  }: let
    system = "x86_64-linux";

    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [
      ];
    };
  in {
    packages.${system} = {
      default = pkgs.stdenv.mkDerivation rec {
        name = "nvim-config";
        src = ./.;

        installPhase = ''
          mkdir -p $out
          cp -r $src/nvim/* $out/
        '';
      };
    };

    homeManagerModules.default = { pkgs, ... }:
    {
      home.file.".config/nvim".source = self.packages.${pkgs.system}.default;
      home.file.".tex/.keep".text = "";

      home.packages = with pkgs; [
        
        texliveFull
        texlivePackages.enumitem
        texlab
        zathura

        gopls
        gofumpt

        clang-tools

        pyright

        rust-analyzer

        ocamlPackages.ocaml-lsp

        typescript-language-server
        vscode-langservers-extracted
      ];

      programs.neovim = {
        enable = true;
        viAlias = true;
        vimAlias = true;

        plugins = with pkgs.vimPlugins; [
          #lsp - env
          nvim-lspconfig
          nvim-cmp
          cmp-nvim-lsp-signature-help
          cmp-nvim-lsp
          
          #lsp - packages
          luasnip

          #filesystem
          neo-tree-nvim
          nvim-web-devicons

          #visuals
          catppuccin-nvim
          
          #autopairs
          nvim-autopairs
          nvim-ts-autotag

          #treesitter
          nvim-treesitter.withAllGrammars

          #navigation
          harpoon2
          plenary-nvim

          #git
          gitsigns-nvim

          vimtex

          #markdown
          render-markdown-nvim
        ];
      };
    };
  };
}
