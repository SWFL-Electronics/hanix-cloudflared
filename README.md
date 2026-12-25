# HaNix Cloudflared

This independent application flake exposes a pinned Cloudflare Tunnel client as
a scheduler-managed HaNix unit. Its token comes from a fleet SOPS secret loaded
as a systemd credential, and the unit has no boot target so only the HaNix
scheduler starts it.

The fleet module sets `services.hanix.hanixapp.cloudflared.enabled` and points
`tokenFile` at the decrypted SOPS path. Cloudflare Tunnel routing remains
configured in Cloudflare; this package does not change DNS or tunnel ingress.

Run `nix flake check` to evaluate the module and verify credential loading and
the scheduler-only unit lifecycle.
