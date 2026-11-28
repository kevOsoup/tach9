import { createHash } from 'node:crypto';
import { mkdir, readdir, readFile, rm, writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const root = fileURLToPath(new URL('../', import.meta.url));
const output = path.join(root, 'dist');

// Publish only game assets. Never deploy the repository, native builds, or secrets.
const files = ['index.html', 'manifest.webmanifest', 'NOTICES.txt', '_headers'];
for (const directory of ['fonts', 'icons']) {
  for (const entry of await readdir(path.join(root, directory), { withFileTypes: true })) {
    if (!entry.isFile()) throw new Error(`Unexpected non-file asset: ${directory}/${entry.name}`);
    files.push(`${directory}/${entry.name}`);
  }
}

const assets = new Map();
const hash = createHash('sha256');
for (const file of files.sort()) {
  const content = await readFile(path.join(root, file));
  assets.set(file, content);
  hash.update(file).update('\0').update(content).update('\0');
}
const serviceWorker = await readFile(path.join(root, 'sw.js'), 'utf8');
hash.update(serviceWorker);
const cache = `starless-${hash.digest('hex').slice(0, 16)}`;
const cacheDeclaration = /^const CACHE='[^']+';/m;
if (!cacheDeclaration.test(serviceWorker)) throw new Error('Service worker cache declaration is missing');
assets.set('sw.js', serviceWorker.replace(cacheDeclaration, `const CACHE='${cache}';`));

await rm(output, { recursive: true, force: true });
for (const [file, content] of assets) {
  const destination = path.join(output, file);
  await mkdir(path.dirname(destination), { recursive: true });
  await writeFile(destination, content);
}
console.log(`Built ${assets.size} public files in dist/ (offline cache: ${cache})`);
