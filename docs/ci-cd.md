# CI/CD

GitHub Actions workflow `.github/workflows/ci-cd.yml` + NixOS module
`nix/module.nix` (exported by this repo's flake) on the production server.
Same model as the app repo (FinanzQuest/FinanzQuest, `docs/ci-cd.md`), minus
Docker: the site is static files served by the host's Caddy.

| Trigger | What runs |
|---|---|
| Pull request | `bun run check`, `bun run build`, build uploaded as artifact |
| Push to `master` | same → deploy to https://finanzquest.app → smoke test |
| Manual (*Run workflow* on `master`) | same as a push: redeploys current `master` |

All actions are pinned to commit SHAs; Dependabot (`.github/dependabot.yml`)
proposes updates weekly.

## Domains after the move

| Domain | Served by |
|---|---|
| `finanzquest.app` | host Caddy, files from `/var/lib/finanzquest-website/current` |
| `app.finanzquest.app` | host Caddy → `127.0.0.1:8080` → the app's Caddy (plain HTTP) |

The host Caddy (`services.caddy`, enabled by this module) owns 80/443 and
gets the certificates for both domains. The app's Docker Caddy moves to
8080/8443 on the host and no longer does TLS itself.

## Deploy: how it works

The server's flake imports this repo's NixOS module. It adds the system user
`finanzquest-website` (no sudo, home `/var/lib/finanzquest-website`, mode
750) and enables `services.caddy` with the virtual hosts. Caddy joins the
user's group to read releases; nothing is world-readable.

The CI deploy key works **only as a forced command**
(`restrict,command="finanzquest-website-ctl"`): no shell, no forwarding, no
other commands. The deploy job makes one SSH call, `deploy <sha> <actor>`,
with stdin = a tar.gz of `build/`. `finanzquest-website-ctl` (code from the
module, pinned by the server's flake, never from the upload):

1. validates the command, sha and actor; caps the upload (200 MB default)
2. unpacks into `releases/.incoming.*`; rejects symlinks, devices and
   bundles without `index.html`
3. moves it to `releases/<sha>` and swaps the `current` symlink atomically
   (no Caddy reload needed)
4. keeps the newest 5 releases (`keepReleases`) for rollback

The workflow then requests `PRODUCTION_URL` until it answers 2xx.

**Rollback**

- on the server: `sudo -iu finanzquest-website finanzquest-website-ctl list`,
  then `... rollback` (previous release) or `... rollback <sha>`
- from GitHub: re-run the *deploy* job of an older `master` run (build
  artifacts are kept for 30 days)

## Setup

### 1. Server flake

```nix
{
  inputs.finanzquest-website = {
    url = "github:FinanzQuest/FinanzQuestWebsite";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, finanzquest, finanzquest-website, ... }: {
    nixosConfigurations.<host> = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        finanzquest.nixosModules.default
        finanzquest-website.nixosModules.default
        {
          services.finanzquest-website = {
            enable = true;
            # domain = "finanzquest.app";              (default)
            # redirectDomains = [ "www.finanzquest.app" ];  (needs DNS)
            deployKeys = [ "ssh-ed25519 AAAA... finanzquest-website-ci-deploy" ];
            appProxy.enable = true;  # app.finanzquest.app -> 127.0.0.1:8080
            openFirewall = true;     # 80/tcp, 443/tcp+udp
          };
          services.caddy.email = "admin@example.org"; # ACME account contact

          # the app's Caddy leaves 80/443 to the host Caddy
          services.finanzquest = {
            httpPort = 8080;
            httpsPort = 8443;
            openFirewall = false; # 8080/8443 stay closed to the internet
          };
        }
      ];
    };
  };
}
```

Use a separate deploy key from the app's (`ssh-keygen -t ed25519 -N "" -C
finanzquest-website-ci-deploy -f deploy_key`).

### 2. App repo changes (FinanzQuest/FinanzQuest)

The app's Caddy now sees every request coming from the host Caddy. To keep
`{client_ip}` (used for GoTrue's signup rate limit) the real client, it has
to trust `X-Forwarded-For` from that proxy. Add at the top of `Caddyfile`:

```caddyfile
{
	servers {
		# Behind the website's host Caddy, set CADDY_TRUSTED_PROXIES=private_ranges
		trusted_proxies static {$CADDY_TRUSTED_PROXIES:127.0.0.1/32}
	}
}
```

and pass the variable to the `gateway` service in `compose.core.yml`:

```yaml
    environment:
      CADDY_HOST: ${CADDY_HOST}
      FRONTEND_URL: ${FRONTEND_URL}
      CADDY_TRUSTED_PROXIES: ${CADDY_TRUSTED_PROXIES:-127.0.0.1/32}
```

Rootless Docker's port forwarding hides the source address, so the host
Caddy shows up from a private address: `private_ranges` is needed. That is
safe only while 8080/8443 are closed in the firewall (otherwise anyone could
send a forged `X-Forwarded-For`).

Update the app repo's `docs/ci-cd.md` to match (ports, new domain).

### 3. App secrets and variables for app.finanzquest.app

In `/var/lib/finanzquest-secrets/env`:

```
CADDY_HOST=http://app.finanzquest.app   # http:// = no ACME in the app's Caddy
CADDY_TRUSTED_PROXIES=private_ranges
SITE_URL=https://app.finanzquest.app
API_URL_SERVER=https://app.finanzquest.app
API_URL_CLIENT=https://app.finanzquest.app
FRONTEND_URL=https://app.finanzquest.app
```

(keep the exact keys and URL format the app uses today; only the host
changes). In the app repo's GitHub settings, update the variables
`API_URL_SERVER`, `API_URL_CLIENT` (inlined into the Next.js build) and
`PRODUCTION_URL`. Also update the GoTrue redirect allow-list and anything
else that hard-codes `https://finanzquest.app`, such as email templates and
OAuth callback URLs.

### 4. This repo's GitHub settings

Secrets (Settings → Secrets and variables → Actions):

| Secret | Value |
|---|---|
| `DEPLOY_HOST` | server hostname or IP |
| `DEPLOY_SSH_KEY` | private half of the website deploy key |
| `DEPLOY_KNOWN_HOSTS` | `ssh-keyscan -t ed25519 <host>`, checked against the server's `/etc/ssh/ssh_host_ed25519_key.pub` |

Variables (optional): `PRODUCTION_URL` (default `https://finanzquest.app`),
`DEPLOY_USER` (default `finanzquest-website`), `DEPLOY_PORT` (default `22`),
`TRY_URL` (target of the "Ausprobieren" buttons, baked in at build time,
default `https://app.finanzquest.app/try`).

Environment `production` (Settings → Environments): *Deployment branches →
Selected branches → `master`*, so only `master` can use the deploy secrets.

### 5. Cutover

1. DNS: add `app.finanzquest.app` (A/AAAA to the server), keep
   `finanzquest.app` pointing at it.
2. Apply the app repo changes (step 2), merge, and let the app CI deploy
   them. Nothing changes yet, since the variable defaults to loopback.
3. Update the app secrets and GitHub variables (step 3).
4. `nixos-rebuild switch` with the config from step 1. Caddy starts but
   cannot bind 80/443 while the app's Caddy still holds them.
5. Move the app's Caddy to the new ports (a rebuild never restarts the
   stack): `sudo systemctl restart finanzquest`, then
   `sudo systemctl restart caddy`. A short downtime while the host Caddy
   gets its certificates.
6. Rebuild the app frontend with the new public URLs: *Run workflow* in the
   app repo.
7. Deploy the website: *Run workflow* here (or push to `master`). Until the
   first deploy, `finanzquest.app` answers 404.
8. Optional: redirect old app links. Paths like `/login` on
   `finanzquest.app` now hit the website. Add redirects in the
   `finanzquest.app` virtual host if links in the wild need them.

## Module test

`nix build .#checks.x86_64-linux.module` boots a VM with the module (domains
under `.localhost`, Caddy's internal CA) and checks the restricted key, a
deploy over SSH, rejection of bad bundles, rollback, file permissions and the
app proxy.
