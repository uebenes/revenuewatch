import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    include: ['tests/**/*.test.ts'],
    // Die Ausgabe-Tests lesen alle Dateien in dist/; auf langsamen Laufwerken
    // (z. B. WSL auf /mnt/…) dauert ein einzelner Test mehrere Sekunden.
    testTimeout: 30_000,
  },
});
