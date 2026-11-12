{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.vault;

  keys = import ./keys.nix;
  signingKey = if cfg.device == null then null else keys.${cfg.device};

  # Git sucht den Eintrag ueber die Mail des Commits, darum jede Kombination.
  # Alle Geraete-Keys, damit jedes Geraet die Commits der anderen pruefen kann.
  mails = [ "johanhaas99@gmail.com" "mail@johanhaas.de" ];
  allowedSigners = pkgs.writeText "allowed_signers" (lib.concatLines
    (lib.concatMap (key: map (mail: ''${mail} namespaces="git" ${key}'') mails)
      (lib.attrValues keys)));

  # ssh-keygen nimmt den Agent aus SSH_AUTH_SOCK (GNOME), nicht den
  # IdentityAgent der SSH-Config. Nur beim Signieren auf rbw umbiegen, sonst
  # fragte schon `git log --show-signature` nach dem Passwort.
  rbw-ssh-keygen = pkgs.writeShellApplication {
    name = "rbw-ssh-keygen";
    runtimeInputs = [ pkgs.openssh pkgs.procps pkgs.coreutils config.programs.rbw.package ];
    text = ''
      if [ "''${1:-}" = -Y ] && [ "''${2:-}" = sign ]; then
        if ! rbw unlocked 2>/dev/null; then
          tty=$(ps -o tty= -p $$ | tr -d ' ')
          case "$tty" in
            pts/*|tty*) RBW_TTY="/dev/$tty" rbw unlock ;;
          esac
        fi
        export SSH_AUTH_SOCK="$XDG_RUNTIME_DIR/rbw/ssh-agent-socket"
      fi
      exec ssh-keygen "$@"
    '';
  };
in {
  options.vault.device = lib.mkOption {
    type = lib.types.nullOr (lib.types.enum (lib.attrNames keys));
    default = null;
    description = "Geraet aus keys.nix, mit dessen Key dieses Profil signiert.";
  };

  config = {
    programs.rbw = {
      enable = true;
      settings = {
        email = "mail@johanhaas.de";
        base_url = "https://vault.johanhaas.de";
        pinentry = pkgs.pinentry-curses;
        lock_timeout = 3600;
      };
    };

    programs.ssh = {
      enable = true;

      # Entsperrt rbw im aufrufenden Terminal; der Agent selbst kennt es nicht.
      extraConfig = ''
        Match exec "rbw unlocked 2>/dev/null || { set -- $(ps -o tty= -p $$); case $1 in pts/*|tty*) RBW_TTY=/dev/$1 rbw unlock;; esac; }; true"
          IdentityAgent ''${XDG_RUNTIME_DIR}/rbw/ssh-agent-socket
      '';
    };

    programs.git = {
      enable = true;

      # Fuer `git log --show-signature`, sonst zeigt git nur einen Fehler.
      settings.gpg.ssh.allowedSignersFile = "${allowedSigners}";

      # Ohne eigenen Key im Tresor bleibt es bei rbw und dem Agent.
      signing = lib.mkIf (cfg.device != null) {
        format = "ssh";
        key = "key::${signingKey}";
        signByDefault = true;
        signer = "${rbw-ssh-keygen}/bin/rbw-ssh-keygen";
      };
    };
  };
}
