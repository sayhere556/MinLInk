'use strict';
const http = require('http');
const fs = require('fs');
const { spawn } = require('child_process');

if (process.env.CLOUDFLARE_TUNNEL_ENABLED === 'true') {
  if (!process.env.TUNNEL_TOKEN) {
    console.error('Cloudflare tunnel is enabled but TUNNEL_TOKEN is missing');
    process.exit(1);
  }
  const { bin } = require('cloudflared');
  const tunnel = spawn(bin, ['tunnel', '--no-autoupdate', 'run'], { stdio: 'inherit' });
  tunnel.on('error', error => {
    console.error('Cloudflare tunnel failed to start:', error.message);
    process.exit(1);
  });
  tunnel.on('exit', (code, signal) => {
    console.error('Cloudflare tunnel stopped:', signal || code);
    process.exit(1);
  });
  for (const signal of ['SIGTERM', 'SIGINT']) {
    process.on(signal, () => {
      tunnel.kill(signal);
      process.exit(0);
    });
  }
}

let content;
try {
  content = JSON.parse(process.env.CONTENT || '[]');
  if (!Array.isArray(content)) throw new Error('CONTENT must be an array');
} catch (error) {
  console.error('Invalid CONTENT:', error.message);
  process.exit(1);
}
const routes = new Map();
for (const item of content) {
  if (!item || typeof item.text !== 'string' || typeof item.href !== 'string') continue;
  const slug = item.text.trim().toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
  if (!slug) continue;
  try {
    const url = new URL(item.href);
    if (!['http:', 'https:', 'mailto:'].includes(url.protocol) || (url.protocol === 'mailto:' && !url.pathname)) continue;
    const path = '/' + slug;
    if (routes.has(path)) throw new Error('Duplicate content path: ' + path);
    routes.set(path, url.href);
  } catch (error) {
    if (error.message.startsWith('Duplicate content path:')) throw error;
    console.error('Skipping invalid content URL for', item.text);
  }
}
const index = fs.readFileSync('/tmp/www/index.html', 'utf8');
let currentIndex = index;
if (['random', 'fully-random'].includes(process.env.APP_THEME)) {
  let choice = -1;
  const themes = process.env.APP_THEME === 'fully-random'
    ? ['light', 'dark', 'custom-light', 'custom-dark', 'browser', 'inverse-browser']
    : ['light', 'dark', 'custom-light', 'custom-dark'];
  function rotateTheme() {
    const next = Math.floor(Math.random() * (choice < 0 ? themes.length : themes.length - 1));
    choice = choice < 0 || next < choice ? next : next + 1;
    const theme = themes[choice];
    currentIndex = index.replace(/<meta name="app-theme"[^>]*>/, tag => {
      tag = tag.replace(/content="(?:fully-)?random"/, `content="${theme}"`);
      return tag;
    });
    setTimeout(rotateTheme, (30 + Math.random() * 60) * 60000);
  }
  rotateTheme();
}
const logo = fs.readFileSync('/tmp/www/logo.png');
const preview = fs.readFileSync('/tmp/www/logo.jpg');
http.createServer((request, response) => {
  if (request.method !== 'GET' && request.method !== 'HEAD') {
    response.writeHead(405, { Allow: 'GET, HEAD' });
    return response.end();
  }
  const path = new URL(request.url, 'http://localhost').pathname;
  const target = routes.get(path.replace(/\/$/, '') || '/');
  if (target) {
    response.writeHead(302, { Location: target, 'Cache-Control': 'no-store' });
    return response.end();
  }
  const isLogo = path === '/logo.png';
  const isPreview = path === '/logo.jpg';
  const headers = { 'Content-Type': isLogo ? 'image/png' : isPreview ? 'image/jpeg' : 'text/html; charset=utf-8' };
  if (!isLogo && !isPreview && ['random', 'fully-random'].includes(process.env.APP_THEME)) headers['Cache-Control'] = 'no-store';
  response.writeHead(200, headers);
  response.end(request.method === 'HEAD' ? undefined : isLogo ? logo : isPreview ? preview : currentIndex);
}).listen(8080, '0.0.0.0');
