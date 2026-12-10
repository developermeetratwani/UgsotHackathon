import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { createApp } from './app.mjs';
import { WorkspaceStore } from './storage.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

// Load gitignored local .env if present (without external dependencies)
const envFile = path.join(__dirname, '.env');
if (fs.existsSync(envFile)) {
  for (const line of fs.readFileSync(envFile, 'utf8').split(/\r?\n/)) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith('#')) continue;
    const eq = trimmed.indexOf('=');
    if (eq > 0) {
      const k = trimmed.slice(0, eq).trim();
      const v = trimmed.slice(eq + 1).trim();
      if (!(k in process.env)) process.env[k] = v;
    }
  }
}

const port = Number(process.env.PORT || 4000);
const store = new WorkspaceStore(path.join(__dirname, 'data'));
await store.init(process.env.MONGODB_URI);

const webDistDir = path.resolve(__dirname, '..', 'build', 'web');
const app = createApp({ store, webDistDir, env: process.env });

app.listen(port, '0.0.0.0', () => {
  console.log(`[StudySprint] Server listening on http://localhost:${port} (LAN 0.0.0.0:${port}, DB: ${store.engineName})`);
});
