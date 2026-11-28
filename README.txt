STARLESS · INSTALLABLE WEB APP

WHAT IS IN THIS FOLDER
  index.html            the whole game
  manifest.webmanifest  name, icon and full-screen settings for "install to home screen"
  sw.js                 offline support: keeps a copy of the game on the phone
  icons/                app icons (1024px is for store listings later)
  fonts/                the two pixel fonts, bundled for offline play
  NOTICES.txt           credits for the bundled fonts and QR library

PUT IT ONLINE
  Use Node 24, run npm ci, then npm run deploy.
  Wrangler builds and publishes only dist/ to Cloudflare Workers Static Assets.
  See README.md for first-time login and automatic GitHub deployments.
  The free address is https://starless.kevosoup.workers.dev.

TELL TESTERS
  Android (Chrome): open the link, tap "Install app" (or menu > Install app).
  iPhone (Safari):  open the link, tap Share > Add to Home Screen. It must be Safari.
  Then play from the new Starless icon. Saves stay on that phone and website address.
  To send feedback: Settings > Tester report, screenshot it, send the screenshot.

UPDATING
  Push to the connected deployment branch, or run npm run deploy.
  The build automatically updates the offline-cache version. The first launch after
  an update can show the old version while the new one downloads; the next launch is new.
