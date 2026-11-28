# Starless

A spacefaring match-three game, formerly Tach 9.

## Cloudflare hosting

Starless uses Cloudflare Workers Static Assets with no server-side Worker,
database, or paid binding. Static requests and asset storage are free. Keep the
account on the Free plan. The free address is `https://starless.kevosoup.workers.dev`.

Use Node 24 (`nvm use` if you use nvm), then:

```sh
npm ci
npm run deploy:check
npm exec wrangler login  # first deployment on a new computer
npm run deploy
```

Wrangler runs the build automatically before every deployment. `npm run build`
copies only the game, manifest, icons, fonts, notices, and response headers to
`dist/`. It generates an offline-cache version from the contents, so every asset
change reaches installed copies. Never publish the repository root or `build/`.
`npm run dev` previews the packaged site with the local Cloudflare runtime.

### Automatic deployments

Connect the existing `starless` Worker under **Settings > Builds** with:

| Setting | Value |
| --- | --- |
| GitHub repository | `kevOsoup/tach9` (your fork) |
| Production branch | `local-server` (the current working branch) |
| Root directory | `/` |
| Build command | Leave empty; Wrangler runs `npm run build` |
| Deploy command | `npm run deploy` |
| Node version | `24` (from `.nvmrc`) |
| Builds for other branches | Disabled |

Once connected, pushes to `local-server` rebuild and deploy through Wrangler.
Cloudflare installs the pinned dependencies from `package-lock.json`. This uses
Workers Builds, so no GitHub Actions deploy secret is required. The Free plan
includes 3,000 build minutes per month; keep paid upgrades disabled.

### Domains and saves

The `workers.dev` address costs $0, including HTTPS. A subdomain of an existing
domain, such as `starless.kevschwartz.com`, also needs no new domain registration.
A separately registered domain has an annual registration/renewal cost. Add a
chosen domain under **Settings > Domains & Routes > Add > Custom Domain**, then
record the custom domain in `wrangler.jsonc` so future deployments preserve it.

Saves live in the browser on each device and are tied to the site's origin.
Changing from localhost or `workers.dev` to a custom domain does not migrate
progress automatically. Renaming the game on the same origin preserves saves.

Sources: [static hosting pricing](https://developers.cloudflare.com/workers/static-assets/billing-and-limitations/),
[Workers Builds setup](https://developers.cloudflare.com/workers/ci-cd/builds/),
[build limits](https://developers.cloudflare.com/workers/ci-cd/builds/limits-and-pricing/).

## Local server

Requires Python 3. From this repository, run:

```sh
./server.sh start
./server.sh status
./server.sh stop
```

Open [http://localhost:8000](http://localhost:8000) after starting. The server runs
in the background, so you can close the terminal. It serves this repository even
when the script is called from another directory and only listens on your computer.
Logs are written to `.local-server.log`; the log and PID file are ignored by Git.
Starting or stopping it again is safe. `status` exits with code 1 when it is stopped.

## Renaming the game

The current title is "Starless". To rename it again:

1. `index.html`: change `const GAME_NAME` (drives the splash title, header, install prompts, `document.title` and the iOS app title at boot), and the two static copies in the head: `<title>` and `<meta name="apple-mobile-web-app-title">`. The `data-gn` spans keep the page text in sync.
2. `manifest.webmanifest`: `name` and `short_name`.
3. `sw.js` and `scripts/build.mjs`: update the cache prefix and header comment. Web builds generate a content hash automatically; changing the prefix drops the old offline cache, not the saved game.
4. `icons/`: replace artwork if the name appears in it. Keep file names or update `manifest.webmanifest` and `index.html` links.
5. `README.md`, `README.txt`, `NOTICES.txt`: title lines.
6. Do **not** change the save keys (`bridgeduty.save.v3`, `bridgeduty.audio`, `bridgeduty.muted`), or every player loses their progress.
7. The in-world "Tach N" goal text is a game term (the speed barrier), not the title, so it stays.
