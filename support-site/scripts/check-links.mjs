import { readdir, readFile } from 'node:fs/promises';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
const root = resolve(join(fileURLToPath(new URL('..', import.meta.url)), 'public'));
const files = (await readdir(root)).filter((file) => file.endsWith('.html'));
const links = new Set(files);
const missing = [];
for (const file of files) {
  const html = await readFile(join(root, file), 'utf8');
  for (const match of html.matchAll(/href="([^"]+\.html)"/g)) if (!links.has(match[1])) missing.push(`${file} -> ${match[1]}`);
}
if (missing.length) { console.error(missing.join('\n')); process.exitCode = 1; }
else console.log(`Checked ${files.length} HTML pages; internal links are valid.`);