import react from '@vitejs/plugin-react';
import { defineConfig, type Plugin } from 'vite';

// file:// pages can't load module scripts, so emit one classic deferred script.
const classicScript = (): Plugin => ({
  name: 'classic-script',
  enforce: 'post',
  transformIndexHtml: (html) => html.replace(/<script type="module" crossorigin/g, '<script defer').replace(/ crossorigin/g, ''),
});

export default defineConfig({
  base: './',
  plugins: [react(), classicScript()],
  build: {
    modulePreload: false,
    assetsInlineLimit: 0,
    rolldownOptions: { output: { format: 'iife' } },
  },
});
