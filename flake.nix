{
  description = "Cloudflare Tunnel as a scheduler-managed HaNix application";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      package = pkgs.cloudflared;
    in {
      packages.${system}.default = package;
      nixosModules.default = ./module.nix;
      hanixApps.cloudflared = {
        schemaVersion = 1;
        appId = "hanix.cloudflared";
        instanceId = "cloudflared";
        version = package.version;
        systems = [ system ];
        capabilities = { web = false; sso = false; storage = false; vip = false; };
        module = self.nixosModules.default;
        inherit package;
        units = [ "cloudflared.service" ];
        mainUnit = "cloudflared.service";
        port = null;
        readiness = "systemd";
        readinessPath = "/health";
        startupTimeout = 60;
        shutdownTimeout = 30;
        resources = { cpuShares = 50; memoryBytes = 134217728; };
        dependencies = [ ];
        storage = [ ];
      };
      checks.${system}.application = pkgs.runCommand "hanix-cloudflared-application" { } ''
        test -e ${./module.nix}
        test -x ${package}/bin/cloudflared
        touch $out
      '';
    };
}
