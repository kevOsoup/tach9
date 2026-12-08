# Starless

A spacefaring match-three game, formerly Tach 9.

## TODO

- [ ] Review and integrate the native iOS/TestFlight work from the `ios` branch.
  Its generated build output and local Xcode settings can remain on disk when
  switching to `main`; shared `.gitignore` rules keep those files out of Changes
  and out of commits.

## Cloudflare hosting

Starless uses Cloudflare Workers Static Assets with no server-side Worker,
database, or paid binding. Static requests and asset storage are free. Keep the
account on the Free plan. Play at [starlessgame.com](https://starlessgame.com).
The free alternate address is `https://starless.kevosoup.workers.dev`.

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

The production source is `Mym111/tach9`, branch `main`. It includes game
build **v160.6** from `v137-terra`, with Starless branding. GitHub Pages follows
`v137-terra` separately; merge future game updates into `main` to release them
on `starlessgame.com`, preserving the Starless name and deployment files.
`.github/workflows/deploy.yml` runs the pinned Wrangler CLI on pushes to `main`
and manual runs from that branch. It installs dependencies with `npm ci`, then
runs `npm run deploy`. The repository guard prevents forks from deploying.

Deployment authentication (already configured; use these steps to rotate the token):

1. Keep the deployment files on `Mym111/tach9` branch `main`.
2. In the Cloudflare `starless` Worker, open **Settings > Builds > API token for
   external CI/CD > Create token** and create a token scoped to this Worker.
3. In GitHub **Settings > Secrets and variables > Actions**, add the token as the
   repository secret `CLOUDFLARE_API_TOKEN`. Never commit its value.
4. Run **Actions > Deploy Starless > Run workflow** on `main` and check that the
   deployment succeeds. Later pushes deploy automatically.

Pushes to `main` deploy automatically. Check **Actions > Deploy Starless** for
status and logs. The live site can also be updated with `npm run deploy` from
an authenticated local checkout.
Cloudflare's direct Git integration does not list another person's personal
repositories, so this project uses GitHub Actions instead of Workers Builds.
Standard GitHub-hosted runners are free for this public repository.

### Domains and saves

`starlessgame.com` is registered with Cloudflare for $11.17 for the first year.
Automatic annual renewal is enabled; the currently quoted renewal is $11.17
and future prices can change. Hosting and HTTPS use Cloudflare's Free plan.
The custom domain is recorded in `wrangler.jsonc`, so Wrangler preserves it on
deployments. The `workers.dev` address remains available at no extra cost.

Saves live in the browser on each device and are tied to the site's origin.
Changing from localhost or `workers.dev` to a custom domain does not migrate
progress automatically. Renaming the game on the same origin preserves saves.

Sources: [static hosting pricing](https://developers.cloudflare.com/workers/static-assets/billing-and-limitations/),
[Wrangler with GitHub Actions](https://developers.cloudflare.com/workers/ci-cd/external-cicd/github-actions/),
[Git integration access](https://developers.cloudflare.com/workers/ci-cd/builds/git-integration/github-integration/).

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

## Player-facing version

`BUILD` in `index.html` is the source of the version shown in Pause, Credits,
the tester badge, and reports. Use `vMAJOR.MINOR.PATCH`; the `v` is a display
prefix, not part of the SemVer value. The migration from `v167.1-starless` to
`v167.1.0` preserves the old release number as a baseline. Earlier release
numbers did not follow these rules.

Name release branches after the displayed version, for example `v167.1.0`.
Create each new release branch from freshly fetched `origin/main`.

For future releases, compatibility means existing saves still load and the
supported game interfaces remain compatible:

- **Patch** (`167.1.1`): compatible bug fixes and corrections.
- **Minor** (`167.2.0`): compatible new gameplay, content, or features; reset patch.
- **Major** (`168.0.0`): incompatible changes, such as dropping support for an
  existing save format; reset minor and patch.

Use a suffix such as `-alpha.1` only for a prerelease. Starless branding belongs
in `GAME_NAME`, so the version no longer uses `-starless` as a suffix.
`package.json`'s `1.0.0` is separate tooling metadata and does not set the version
players see. `SAVE_VER` separately controls save migrations.

When releasing, update `BUILD` and the source `CACHE` identifier in `sw.js`
(for example, `starless-v167-1-1` for `v167.1.1`). The source cache is used by
`./server.sh start`; packaged builds generate their cache identifier from asset
contents. Run `npm run build`, then verify the version in Pause and Credits at
[localhost:8000](http://localhost:8000). If an existing tab still shows the old
version, reload after the service worker update completes.

## Renaming the game

The current title is "Starless". To rename it again:

1. `index.html`: change `const GAME_NAME` (drives the splash title, header, install prompts, `document.title` and the iOS app title at boot), and the two static copies in the head: `<title>` and `<meta name="apple-mobile-web-app-title">`. The `data-gn` spans keep the page text in sync.
2. `manifest.webmanifest`: `name` and `short_name`.
3. `sw.js` and `scripts/build.mjs`: update the cache prefix and header comment. Web builds generate a content hash automatically; changing the prefix drops the old offline cache, not the saved game.
4. `icons/`: replace artwork if the name appears in it. Keep file names or update `manifest.webmanifest` and `index.html` links.
5. `README.md`, `README.txt`, `NOTICES.txt`: title lines.
6. Do **not** change the save keys (`bridgeduty.save.v3`, `bridgeduty.audio`, `bridgeduty.muted`), or every player loses their progress.
7. The in-world "Tach N" goal text is a game term (the speed barrier), not the title, so it stays.
