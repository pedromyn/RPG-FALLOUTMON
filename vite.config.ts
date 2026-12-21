import { defineConfig } from 'vite';
import { viteSingleFile } from 'vite-plugin-singlefile';

// One self-contained HTML file: easy to share and to upload to itch.io.
export default defineConfig({ plugins: [viteSingleFile()] });
