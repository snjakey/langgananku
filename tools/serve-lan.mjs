#!/usr/bin/env node
// Server statis untuk akses LAN (mis. dibuka dari iPhone di WiFi yang sama).
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';

const root = path.resolve(process.argv[2] || 'app/build/web');
const PORT = Number(process.env.PORT || 8090);
const HOST = process.env.HOST || '0.0.0.0';

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.svg': 'image/svg+xml',
  '.wasm': 'application/wasm',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.ico': 'image/x-icon',
  '.map': 'application/json; charset=utf-8',
  '.symbols': 'text/plain; charset=utf-8',
};

function send(res, code, body, type = 'text/plain; charset=utf-8') {
  res.writeHead(code, {
    'Content-Type': type,
    'Cache-Control': 'no-store',
  });
  res.end(body);
}

const server = http.createServer((req, res) => {
  const url = new URL(req.url, `http://${req.headers.host || 'localhost'}`);
  let rel = decodeURIComponent(url.pathname);
  if (rel === '/' || rel === '') rel = '/index.html';
  const file = path.resolve(root, '.' + rel);
  if (!file.startsWith(root)) return send(res, 403, 'Ditolak');

  fs.stat(file, (err, stat) => {
    if (err || !stat.isFile()) {
      if (!path.extname(rel)) {
        return fs.readFile(path.join(root, 'index.html'), (e2, data) => {
          if (e2) return send(res, 404, 'Tidak ditemukan');
          send(res, 200, data, MIME['.html']);
        });
      }
      return send(res, 404, 'Tidak ditemukan');
    }
    const type = MIME[path.extname(file).toLowerCase()] || 'application/octet-stream';
    res.writeHead(200, {
      'Content-Type': type,
      'Content-Length': stat.size,
      'Cache-Control': 'no-store',
    });
    fs.createReadStream(file).pipe(res);
  });
});

server.listen(PORT, HOST, () => {
  console.log(`Langgananku (LAN): http://${HOST}:${PORT} (root: ${root})`);
});
