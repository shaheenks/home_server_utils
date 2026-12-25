# home_server_utils

The home page at `https://www.shaheenks.co.in`, published with GitHub Pages.

| Path | Purpose |
|---|---|
| [home/index.html](home/index.html) | The page, with its own styles. The only published folder is `home/` |
| [home/dashboard/index.html](home/dashboard/index.html) | Sends the old `/dashboard/` address to `https://dashboard.shaheenks.co.in` |
| [.github/workflows/pages.yml](.github/workflows/pages.yml) | Publishes `home/` on each push to `main` that changes it |

- **To add a link,** copy one of the cards.
- **The System status card** counts the servers that answer their status agent's public `/ping`. The agents are listed at the bottom of the page. They only accept requests from `shaheenks.co.in`, its subdomains and `localhost:8080`.
- **The domain** is set in the repo's **Settings → Pages**.
- **To preview,** run `make serve` and open `http://localhost:8080`.

The profile page it links to is [a separate repo](https://github.com/shaheenks/about). The status dashboard and the status agent used to be here and moved to the private `home-lab` repo.
