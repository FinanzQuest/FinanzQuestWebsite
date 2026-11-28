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

## Server layout

One NixOS server (`162.55.52.117`). The host Caddy (`services.caddy`) owns
80/443 and terminates TLS for every domain; everything else listens on
localhost only.

| Domain | Served by |
|---|---|
| `finanzquest.app` | host Caddy, files from `/var/lib/finanzquest-website/current` (this module) |
| `www.finanzquest.app` | host Caddy, redirect to `https://finanzquest.app` (this module) |
| `app.finanzquest.app` | host Caddy → `127.0.0.1:8080` → the app's Caddy, plain HTTP (this module's `appProxy`) |
| `n8n.joski.dev`, `dav.joski.dev` | host Caddy → local services (server config) |

DNS (A records, all to `162.55.52.117`): `@`, `app`, `www`.

The app stack (`services.finanzquest`) publishes its Caddy on 8080/8443,
closed in the firewall. Before the move the server config had its own
`"finanzquest.app"` virtual host proxying to 8080; the website module now
defines that domain instead.

## Deploy: how it works

The server's flake imports this repo's NixOS module. It adds the system user
`finanzquest-website` (no sudo, home `/var/lib/finanzquest-website`, mode
750), enables `services.caddy` and adds the virtual hosts above. Caddy joins
the user's group to read releases; nothing is world-readable.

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

### 1. Deploy key

On your own machine, separate from the app's key:

```bash
cd "$(mktemp -d)"
ssh-keygen -t ed25519 -N "" -C finanzquest-website-ci-deploy -f deploy_key
cat deploy_key.pub   # -> deployKeys in the server config (step 2)
gh secret set DEPLOY_SSH_KEY --repo FinanzQuest/FinanzQuestWebsite < deploy_key
```

Delete `deploy_key` after the test in step 6. If it leaks, generate a new
pair and replace both the `deployKeys` entry and the secret.

### 2. Server config

Flake input (server flake, next to the app's input):

```nix
inputs.finanzquest-website = {
  url = "github:FinanzQuest/FinanzQuestWebsite";
  inputs.nixpkgs.follows = "nixpkgs";
};
# ...
modules = [
  # ...
  finanzquest.nixosModules.default
  finanzquest-website.nixosModules.default
];
```

`configuration.nix`:

```nix
  # --- FinanzQuest app (app.finanzquest.app) ---
  services.finanzquest = {
    enable = true;
    environmentFile = "/var/lib/finanzquest-secrets/env";
    deployKeys = [ "ssh-ed25519 AAAA... finanzquest-ci-deploy" ];
    # behind the host Caddy: plain HTTP on localhost, no TLS inside the stack
    httpPort = 8080;
    httpsPort = 8443;
    openFirewall = false;
  };

  # --- FinanzQuest website (finanzquest.app) ---
  # Adds the Caddy vhosts finanzquest.app (static site), www.finanzquest.app
  # (redirect) and app.finanzquest.app (-> 127.0.0.1:8080, the app above).
  services.finanzquest-website = {
    enable = true;
    deployKeys = [ "ssh-ed25519 AAAA... finanzquest-website-ci-deploy" ];
    redirectDomains = [ "www.finanzquest.app" ];
    appProxy.enable = true;
  };

  services.caddy = {
    enable = true;
    virtualHosts = {
      # finanzquest.app, www and app.finanzquest.app come from the website module
      "n8n.joski.dev".extraConfig = "reverse_proxy 127.0.0.1:5678";
      "dav.joski.dev".extraConfig = "reverse_proxy 127.0.0.1:8090";
    };
  };
  networking.firewall.allowedTCPPorts = [ 80 443 ];
  networking.firewall.allowedUDPPorts = [ 443 ]; # HTTP/3
```

Do not keep a `"finanzquest.app"` entry in `services.caddy.virtualHosts`
yourself: NixOS merges both definitions into one site block without an
error, so requests would go to both `reverse_proxy` and `file_server`.

### 3. App repo changes (FinanzQuest/FinanzQuest)

The app's Caddy sees every request coming from the host Caddy, so
`{client_ip}` (GoTrue's signup rate limit) is the proxy, not the user: all
users share one rate limit. This was already the case before the move. To
fix it, trust `X-Forwarded-For` from the proxy. Add at the top of
`Caddyfile`:

```caddyfile
{
	servers {
		# Behind the host Caddy, set CADDY_TRUSTED_PROXIES=private_ranges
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
safe only while 8080/8443 stay closed in the firewall (otherwise anyone
could send a forged `X-Forwarded-For`).

### 4. App secrets and variables for app.finanzquest.app

In `/var/lib/finanzquest-secrets/env`:

```
CADDY_HOST=http://app.finanzquest.app   # http:// = no ACME in the app's Caddy
CADDY_TRUSTED_PROXIES=private_ranges    # after step 3 is deployed
SITE_URL=https://app.finanzquest.app
API_URL_SERVER=https://app.finanzquest.app
API_URL_CLIENT=https://app.finanzquest.app
FRONTEND_URL=https://app.finanzquest.app
```

(keep the exact keys and URL format the app uses today; only the host
changes). In the app repo's GitHub settings, update the variables
`API_URL_SERVER`, `API_URL_CLIENT` (inlined into the Next.js build) and
`PRODUCTION_URL`. Also update the GoTrue redirect allow-list and anything
else that hard-codes `https://finanzquest.app`, such as the email templates
(links in Brevo mails) and OAuth callback URLs. The Brevo DKIM records stay
as they are.

### 5. This repo's GitHub settings

Secrets (Settings → Secrets and variables → Actions):

| Secret | Value |
|---|---|
| `DEPLOY_HOST` | `162.55.52.117` (or the server's hostname) |
| `DEPLOY_SSH_KEY` | private half of the website deploy key (step 1) |
| `DEPLOY_KNOWN_HOSTS` | `ssh-keyscan -t ed25519 <host>`; compare `ssh-keygen -lf` of it with `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub` on the server |

Variables (optional): `PRODUCTION_URL` (default `https://finanzquest.app`),
`DEPLOY_USER` (default `finanzquest-website`), `DEPLOY_PORT` (default `22`).

Environment `production` (Settings → Environments): *Deployment branches →
Selected branches → `master`*, so only `master` can use the deploy secrets.

### 6. Cutover

DNS is already in place (`@`, `app`, `www` → `162.55.52.117`). The app
already runs on 8080 behind the host Caddy, so no ports move and the app
stack is not restarted.

1. App: apply step 3, merge, let the app CI deploy it (no effect yet, the
   variable defaults to loopback).
2. App: update the secrets and GitHub variables (step 4), then *Run
   workflow* in the app repo so the frontend is rebuilt with the new URLs.
   The app's CI deploy restarts the stack with the new `.env`.
3. `nixos-rebuild switch` with the config from step 2. Caddy reloads, gets
   certificates for `app.` and `www.`, and from now on `finanzquest.app`
   serves the website (404 until the first deploy).
4. Website: *Run workflow* here (or merge to `master`).
5. Check:
   - `curl -I https://finanzquest.app` → 200
   - `curl -I https://www.finanzquest.app` → 308 to `https://finanzquest.app/`
   - `curl -I https://app.finanzquest.app` → the app
   - `ssh -i deploy_key finanzquest-website@162.55.52.117 id` → `error: this
     key may only run: deploy ...`; then delete `deploy_key`
6. Optional: old app links such as `finanzquest.app/login` now hit the
   website. Add redirects to the `finanzquest.app` virtual host if links in
   the wild need them.

Until step 3 the host Caddy still sends `finanzquest.app` to the app, but
with `CADDY_HOST=http://app.finanzquest.app` the app's Caddy only answers
for the new name. To avoid downtime in between, set both for the switchover
and drop the old one after step 3:

```
CADDY_HOST=http://app.finanzquest.app, http://finanzquest.app
```

## Module test

`nix build .#checks.x86_64-linux.module` boots a VM with the module (domains
under `.localhost`, Caddy's internal CA) and checks the restricted key, a
deploy over SSH, rejection of bad bundles, rollback, file permissions, the
`www` redirect and the app proxy.
