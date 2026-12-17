import { writeFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import type { AstroIntegration } from 'astro';
import { htaccess } from './htaccess.ts';

/** Schreibt nach dem Build die .htaccess ins Ausgabeverzeichnis. */
export function writeHtaccess(): AstroIntegration {
  return {
    name: 'revenuewatch-htaccess',
    hooks: {
      'astro:build:done': async ({ dir }) => {
        await writeFile(fileURLToPath(new URL('.htaccess', dir)), htaccess());
      },
    },
  };
}
