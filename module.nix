{ config, lib, ... }:

let
  settings = config.services.hanix.hanixapp.cloudflared;
in {
  options.services.hanix.hanixapp.cloudflared = {
    package = lib.mkOption {
      type = lib.types.package;
      default = null;
    };
    tokenFile = lib.mkOption {
      type = lib.types.path;
      default = "/run/secrets/cloudflare-tunnel-token";
      description = "SOPS-provisioned Cloudflare Tunnel token file.";
    };
  };

  config = lib.mkIf settings.enabled {
    assertions = [
      {
        assertion = settings.package != null;
        message = "enabled HaNix Cloudflared app requires its pinned package";
      }
    ];

    systemd.services.cloudflared = {
      description = "Cloudflare Tunnel managed by HaNix";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = lib.mkForce [ ];
      serviceConfig = {
        DynamicUser = true;
        ExecStart = "${settings.package}/bin/cloudflared tunnel run --no-autoupdate --token-file %d/tunnel-token";
        LoadCredential = [ "tunnel-token:${settings.tokenFile}" ];
        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectHome = true;
        ProtectSystem = "strict";
        Restart = "on-failure";
        RestartSec = "5s";
        TimeoutStopSec = "30s";
      };
    };
  };
}
