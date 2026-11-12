{
  imports = [
    ../programs
    ../programs/librewolf/desktop.nix
    ../terminal
    ../visuals/stylix
    ../vault
  ];

  # Signiert noch nicht: Der Desktop braucht dafuer einen eigenen Key im
  # Tresor, der dann in keys.nix kommt.
}
