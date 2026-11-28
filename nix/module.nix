# NixOS module: serve the static FinanzQuest website (finanzquest.app) with the
# host's Caddy, deployed by GitHub Actions. Optionally also fronts the app
# (app.finanzquest.app), whose own Caddy then moves off 80/443.
#
# In the server's flake:
#   inputs.finanzquest-website.url = "github:FinanzQuest/FinanzQuestWebsite";
#   modules = [ inputs.finanzquest-website.nixosModules.default ];
#   services.finanzquest-website = {
#     enable = true;
#     deployKeys = [ "ssh-ed25519 AAAA... finanzquest-website-ci-deploy" ];
#     appProxy.enable = true;   # app.finanzquest.app -> 127.0.0.1:8080
#     openFirewall = true;
#   };
#   services.finanzquest = { httpPort = 8080; httpsPort = 8443; ... };
#
# - system user `finanzquest-website`: no sudo, no shell for the deploy key
#   (SSH forced command + `restrict`), owns only $stateDir
# - releases live in $stateDir/releases/<sha>, `current` points at the live
#   one; Caddy reads them through the user's group
# - services.caddy is enabled and owns 80/443 (TLS for every domain below)
# Docs: docs/ci-cd.md
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.finanzquest-website;
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    types
    ;

  ctl = pkgs.writeShellApplication {
    name = "finanzquest-website-ctl";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.findutils
      pkgs.gnutar
      pkgs.gzip
    ];
    text = ''
      STATE_DIR=${lib.escapeShellArg cfg.stateDir}
      KEEP_RELEASES=${toString cfg.keepReleases}
      MAX_BUNDLE_BYTES=${toString cfg.maxBundleBytes}
    ''
    + builtins.readFile ./website-ctl.sh;
  };

  securityHeaders = ''
    header {
      Strict-Transport-Security "max-age=31536000"
      X-Content-Type-Options "nosniff"
      Referrer-Policy "strict-origin-when-cross-origin"
      X-Frame-Options "DENY"
      Permissions-Policy "camera=(), microphone=(), geolocation=()"
      -Server
    }
  '';
in
{
  options.services.finanzquest-website = {
    enable = mkEnableOption "the FinanzQuest website (static files served by the host Caddy, deployed by CI)";

    domain = mkOption {
      type = types.str;
      default = "finanzquest.app";
      description = "Domain the website is served on.";
    };

    redirectDomains = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "www.finanzquest.app" ];
      description = "Domains that permanently redirect to `domain` (each needs DNS, Caddy fetches a certificate for it).";
    };

    user = mkOption {
      type = types.str;
      default = "finanzquest-website";
      description = "System user that owns the deployed releases.";
    };

    stateDir = mkOption {
      type = types.str;
      default = "/var/lib/finanzquest-website";
      description = "Home of the service user: releases/ and the `current` symlink Caddy serves.";
    };

    deployKeys = mkOption {
      type = types.listOf types.str;
      default = [ ];
      description = "SSH public keys allowed to deploy (CI). They can only run the deploy command.";
    };

    keepReleases = mkOption {
      type = types.ints.positive;
      default = 5;
      description = "Releases kept on disk for `finanzquest-website-ctl rollback`.";
    };

    maxBundleBytes = mkOption {
      type = types.ints.positive;
      default = 200 * 1024 * 1024;
      description = "Upper limit for one uploaded build (compressed).";
    };

    appProxy = {
      enable = mkEnableOption "reverse proxying the FinanzQuest app through the host Caddy";

      domain = mkOption {
        type = types.str;
        default = "app.finanzquest.app";
        description = "Public domain of the app.";
      };

      upstream = mkOption {
        type = types.str;
        default = "127.0.0.1:8080";
        description = ''
          Plain-HTTP address of the app's own Caddy, i.e. services.finanzquest.httpPort
          on localhost. The app's CADDY_HOST must be "http://<domain>" so it
          does not try to get certificates itself.
        '';
      };
    };

    openFirewall = mkOption {
      type = types.bool;
      default = false;
      description = "Open 80/tcp, 443/tcp and 443/udp (HTTP/3) in the NixOS firewall.";
    };

    package = mkOption {
      type = types.package;
      readOnly = true;
      default = ctl;
      description = "The finanzquest-website-ctl script (for reference).";
    };
  };

  config = mkIf cfg.enable {
    warnings = lib.optional (cfg.deployKeys == [ ]) "services.finanzquest-website.deployKeys is empty: CI cannot deploy.";

    users.groups.${cfg.user} = { };
    users.users.${cfg.user} = {
      isSystemUser = true;
      group = cfg.user;
      description = "FinanzQuest website deploys";
      home = cfg.stateDir;
      createHome = true;
      # Caddy traverses via the group; releases are extracted with umask 027
      homeMode = "750";
      # login shell for the forced command; the key itself cannot get a shell
      shell = pkgs.bashInteractive;
      # only in this user's profile: sudo -iu finanzquest-website finanzquest-website-ctl list
      packages = [ ctl ];
      openssh.authorizedKeys.keys = map (
        key: ''restrict,command="${ctl}/bin/finanzquest-website-ctl" ${key}''
      ) cfg.deployKeys;
    };

    # read-only access to the releases, nothing else
    users.users.${config.services.caddy.user}.extraGroups = [ cfg.user ];

    services.caddy = {
      enable = true;

      virtualHosts = {
        ${cfg.domain}.extraConfig = ''
          root * ${cfg.stateDir}/current
          encode zstd gzip
          ${securityHeaders}
          # SvelteKit's hashed assets never change under the same name
          @immutable path /_app/immutable/*
          header @immutable Cache-Control "public, max-age=31536000, immutable"
          # prerendered routes: /impressum -> impressum.html or impressum/index.html
          try_files {path} {path}.html {path}/index.html
          file_server
        '';
      }
      // lib.genAttrs cfg.redirectDomains (_: {
        extraConfig = "redir https://${cfg.domain}{uri} permanent";
      })
      // lib.optionalAttrs cfg.appProxy.enable {
        ${cfg.appProxy.domain}.extraConfig = ''
          # sets X-Forwarded-For/-Proto/-Host; the app's Caddy must trust it
          # (CADDY_TRUSTED_PROXIES, see docs/ci-cd.md)
          reverse_proxy ${cfg.appProxy.upstream}
        '';
      };
    };

    networking.firewall = mkIf cfg.openFirewall {
      allowedTCPPorts = [
        80
        443
      ];
      allowedUDPPorts = [ 443 ];
    };
  };
}
