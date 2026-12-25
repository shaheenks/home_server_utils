# home_server_utils

Website for the home servers: a welcome page and a status dashboard, hosted on Cloudflare Workers.

The dashboard queries a small **status agent** on each server directly from the browser:

| Server | Agent URL |
|---|---|
| Linux (Ubuntu) | `https://dev.shaheenks.co.in/agent/` |
| Raspberry Pi | `https://rpi.shaheenks.co.in/agent/` |
| Windows PC | `https://pc.shaheenks.co.in/agent/` |

The agent's code, config and install steps moved to the private `home-lab` repo, in `apps/status-agent/`. The last
version here is at commit `3fafcfc`.

## Structure

```
home_server_utils/
├── public/                 ← website: the only folder uploaded to Cloudflare
│   ├── index.html          ← welcome page (/)
│   ├── config.js           ← servers, refresh interval, branding (shared by both pages)
│   └── dashboard/          ← system dashboard (/dashboard/)
│       ├── index.html
│       └── app.js
├── Makefile                ← serve locally, publish
└── wrangler.jsonc          ← Cloudflare Workers deploy config
```

## Agent API

| Endpoint | Description |
|---|---|
| `GET /ping` | `{"ok": true, "hostname": "..."}` — reachability check |
| `GET /status` | Returns host info. With `Authorization: Bearer <token>`, it also returns the `network` addresses, runs all probes in parallel and returns their results in `groups` (see below) |
| `POST /power` | `{"action": "shutdown" \| "reboot"}` with `Authorization: Bearer <token>`. Returns `202`, then acts after 3s |

The token is the server's power token (created separately, with `make token` or `token.ps1`: see the agent's README in `home-lab`). Without a valid token, `/status` still returns the rest, with `"network": {}`, `"groups": []` and `"authorized": false`. No probes run, so `"overall": "ok"` then only means that the agent answers. An invalid token gets the same response after a 1s delay. A server with no token never shows its addresses or checks.

```json
{
  "overall": "ok",
  "checked_at": "2026-09-25T16:30:00Z",
  "server_hostname": "shaheen-homelab",
  "uptime": "3d 4h 12m",
  "network": { "enp1s0": { "ipv4": ["192.168.1.10"], "ipv6": ["2001:db8::1"] } },
  "groups": [],
  "power_enabled": true,
  "authorized": true
}
```

With probes configured, each group lists its results:

```json
"groups": [
  { "id": "system", "label": "Service Health", "services": [
    { "id": "ssh", "name": "SSH (22)", "status": "ok", "latency_ms": 1, "detail": "TCP 22 open" }
  ]}
]
```

A service's `status` is `ok`, `degraded` or `down`. The dashboard shows the Reboot and Shut down buttons only when `power_enabled` is true.

This is the interface the dashboard depends on. If it changes in the agent, change the dashboard too.

### Tokens and power actions

- **Tokens on the dashboard:** each server has its own token. Click **Tokens** in the header to add, change or clear them. They're saved in localStorage, so they stay in that browser, across tabs and restarts, until cleared in the dialog. A token unlocks that server's Network card, its service checks and its **Reboot** and **Shut down** buttons, which stay hidden until its token is saved. A rejected token is dropped, and the dialog marks it as rejected.
- **Using it:** the dashboard asks for confirmation before acting. After a shutdown, the server stays off until someone powers it on physically.

## Pages

The site has two pages:

- **Welcome page** (`/`): a title and tagline, a link to the dashboard, and a **Services** list. Services that run the status agent show an online/unreachable dot from the agent's public `/ping`; others, such as OpenWebRX, get an Open link.
- **System dashboard** (`/dashboard/`): for each server, its status, host information, network addresses, service groups, and power buttons.

To add a server to the dashboard, add an entry to `SERVERS` in [public/config.js](public/config.js). The welcome page lists only what's in `HOME_SERVICES`, in that order.

### Configuration

All settings are in [public/config.js](public/config.js):

| Setting | Purpose |
|---|---|
| `SERVERS` | `{ id, name, agent_url }` per server; `agent_url` is the `/agent` base without a trailing slash |
| `REFRESH_INTERVAL_S` | Interval for the Auto toggle (off by default); the page also refreshes when the tab becomes visible |
| `SITE_TITLE` | Dashboard page title and header |
| `HOME_TITLE`, `HOME_TAGLINE` | Welcome page heading and the line under it |
| `HOME_SERVICES` | Welcome page Services list, in order: `{ name, server }` for a `SERVERS` id (status dot) or `{ name, url }` (Open link) |

Probes, interfaces and allowed origins are part of the agent's config, in `home-lab`, not here.

### Local development

```bash
make serve                  # serves public/ at http://localhost:8080 (allowed by all agent configs)
                            # dashboard: http://localhost:8080/dashboard/
```

### Deploy to Cloudflare Workers

The website is the static files in `public/`, with no build step. [wrangler.jsonc](wrangler.jsonc) uploads that folder as Worker static assets, and nothing else in the repo is published.

**From your machine** (needs Node.js):

```bash
npx wrangler login          # first time only
make publish                # = npx wrangler deploy
```

**Or from Git:** in the Cloudflare dashboard, go to **Workers & Pages → Create → Import a repository**, pick `home_server_utils`, leave the build command empty, and set the deploy command to `npx wrangler deploy`. Every push to the production branch then redeploys.

Then, in the Cloudflare dashboard, go to **Workers & Pages → <your Worker> → Settings → Domains & Routes** and add a custom domain under `shaheenks.co.in`, e.g. `status.shaheenks.co.in`.

The Worker name comes from `name` in `wrangler.jsonc`. If your existing Worker has a different name, change it to match, or the deploy creates a second Worker.

> The dashboard must be served from `shaheenks.co.in` or one of its subdomains. The agents only accept requests from those origins (plus `localhost:8080`), so on the default `*.workers.dev` URL the page loads but every server shows as unreachable. To use another origin, add it to `allowed_origins` in the agent's config for each server, in `home-lab`, and reinstall the agents.

After deploying, open the page and check the browser's Network tab. Requests to `/agent/ping` and `/agent/status` should return 200 with an `Access-Control-Allow-Origin` header matching the dashboard's domain.
