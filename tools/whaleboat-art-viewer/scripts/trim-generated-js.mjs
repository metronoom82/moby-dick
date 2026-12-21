import { readdir, readFile, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

async function normalize(directory) {
  for (const entry of await readdir(directory, { withFileTypes: true })) {
    const filePath = join(directory, entry.name);
    if (entry.isDirectory()) {
      await normalize(filePath);
    } else if (entry.name.endsWith('.js')) {
      const source = await readFile(filePath, 'utf8');
      await writeFile(filePath, source.replace(/[\t ]+$/gm, ''));
    }
  }
}

await normalize(fileURLToPath(new URL('../static/assets/', import.meta.url)));
