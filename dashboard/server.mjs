#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import { URL } from 'node:url';
import { execFile } from 'node:child_process';

const argv = process.argv.slice(2);
const projectArg = argv.indexOf('--project');
const root = path.resolve(projectArg >= 0 ? argv[projectArg + 1] : process.cwd());
const PORT = Number(process.env.PORT || 4000);

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.pdf': 'application/pdf',
  '.md': 'text/markdown; charset=utf-8',
  '.log': 'text/plain; charset=utf-8',
  '.txt': 'text/plain; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff2': 'font/woff2',
  '.wasm': 'application/wasm',
};

const ALLOWED = ['design', 'promo', 'docs', '.builder/artifacts', '.builder/logs'];

function within(base, target) {
  const rel = path.relative(base, target);
  return rel === '' || (!rel.startsWith('..') && !path.isAbsolute(rel));
}

function resolveAllowed(relative) {
  const clean = decodeURIComponent(relative).replace(/^[/\\]+/, '');
  const abs = path.resolve(root, clean);
  for (const dir of ALLOWED) {
    const base = path.resolve(root, dir);
    if (within(base, abs)) return abs;
  }
  return null;
}

function sendJson(res, code, data) {
  const body = JSON.stringify(data);
  res.writeHead(code, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    'Content-Length': Buffer.byteLength(body),
  });
  res.end(body);
}

function sendFile(res, file, cache = 'no-store') {
  fs.stat(file, (err, stat) => {
    if (err || !stat.isFile()) {
      res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
      res.end('File tidak ditemukan');
      return;
    }
    const ext = path.extname(file).toLowerCase();
    res.writeHead(200, {
      'Content-Type': MIME[ext] || 'application/octet-stream',
      'Content-Length': stat.size,
      'Cache-Control': cache,
      'Access-Control-Allow-Origin': '*',
    });
    fs.createReadStream(file).pipe(res);
  });
}

function readStatus() {
  try {
    return JSON.parse(fs.readFileSync(path.join(root, '.builder/status.json'), 'utf8'));
  } catch {
    return null;
  }
}

function readEvents(limit = 300) {
  try {
    const lines = fs
      .readFileSync(path.join(root, '.builder/events.jsonl'), 'utf8')
      .trim()
      .split('\n')
      .filter(Boolean);
    return lines.slice(-limit).map((line) => {
      try {
        return JSON.parse(line);
      } catch {
        return { t: '', stage: '', level: 'info', msg: line };
      }
    });
  } catch {
    return [];
  }
}

function listLogs() {
  const dir = path.join(root, '.builder/logs');
  try {
    return fs
      .readdirSync(dir)
      .filter((name) => name.endsWith('.log'))
      .map((name) => `.builder/logs/${name}`)
      .sort();
  } catch {
    return [];
  }
}

function gitLog(callback) {
  execFile(
    'git',
    ['log', '-n', '30', '--date=iso', '--pretty=format:%h|%ad|%s', '--name-status'],
    { cwd: root, timeout: 6000, maxBuffer: 1024 * 1024, windowsHide: true },
    (err, stdout) => {
      if (err) return callback([]);
      const commits = [];
      let current = null;
      for (const raw of stdout.split(/\r?\n/)) {
        const line = raw.trimEnd();
        if (!line.trim()) continue;
        if (line.includes('|') && /^[0-9a-f]{7,40}\|/.test(line)) {
          const [hash, date, ...subject] = line.split('|');
          current = { hash, date, subject: subject.join('|'), files: [] };
          commits.push(current);
        } else if (current && /^[A-Z]\t/.test(line)) {
          const [status, ...file] = line.split('\t');
          current.files.push({ status, path: file.join('\t') });
        }
      }
      callback(commits);
    },
  );
}

const clients = new Set();
let pendingAreas = new Set();
let debounce = null;

function broadcast() {
  const areas = [...pendingAreas];
  pendingAreas = new Set();
  if (!areas.length || !clients.size) return;
  const payload = `event: update\ndata: ${JSON.stringify({ areas })}\n\n`;
  for (const res of clients) {
    try {
      res.write(payload);
    } catch {
      clients.delete(res);
    }
  }
}

function schedule(area) {
  pendingAreas.add(area);
  clearTimeout(debounce);
  debounce = setTimeout(broadcast, 380);
}

function watchArea(relative, area) {
  const dir = path.join(root, relative);
  if (!fs.existsSync(dir)) return;
  try {
    fs.watch(dir, { recursive: true }, (event, filename) => {
      const name = (filename || '').toString().replace(/\\/g, '/');
      if (area === 'builder' && name.startsWith('artifacts/live')) return;
      let label = area;
      if (area === 'builder') {
        if (name.startsWith('artifacts/')) label = 'artifacts';
        else if (name.startsWith('logs/')) label = 'log';
        else label = 'status';
      }
      schedule(label);
    });
  } catch (err) {
    console.error(`Gagal memantau ${relative}:`, err.message);
  }
}

for (const [dir, area] of [
  ['.builder', 'builder'],
  ['design', 'design'],
  ['promo', 'promo'],
  ['docs', 'docs'],
]) {
  watchArea(dir, area);
}

const server = http.createServer((req, res) => {
  const url = new URL(req.url, `http://${req.headers.host || 'localhost'}`);

  if (req.method === 'OPTIONS') {
    res.writeHead(204, { 'Access-Control-Allow-Origin': '*' });
    return res.end();
  }

  if (url.pathname === '/' || url.pathname === '/index.html') {
    return sendFile(res, path.join(root, 'dashboard/index.html'));
  }

  if (url.pathname === '/api/status') {
    return sendJson(res, 200, { status: readStatus(), events: readEvents() });
  }

  if (url.pathname === '/api/log') {
    const rel = url.searchParams.get('path') || '';
    const lines = Math.min(Number(url.searchParams.get('lines') || 300), 2000);
    const target = path.resolve(root, rel);
    const logsDir = path.resolve(root, '.builder/logs');
    if (!within(logsDir, target)) {
      return sendJson(res, 403, { error: 'Akses log ditolak' });
    }
    try {
      const content = fs.readFileSync(target, 'utf8').split(/\r?\n/);
      return sendJson(res, 200, {
        path: rel,
        lines: content.slice(-lines),
      });
    } catch {
      return sendJson(res, 404, { error: 'Log tidak ditemukan', lines: [] });
    }
  }

  if (url.pathname === '/api/logs') {
    return sendJson(res, 200, { logs: listLogs() });
  }

  if (url.pathname === '/api/git') {
    return gitLog((commits) => sendJson(res, 200, { commits }));
  }

  if (url.pathname === '/events') {
    res.writeHead(200, {
      'Content-Type': 'text/event-stream',
      'Cache-Control': 'no-cache, no-transform',
      Connection: 'keep-alive',
      'Access-Control-Allow-Origin': '*',
    });
    res.write('retry: 3000\n\n');
    res.write(`event: hello\ndata: {}\n\n`);
    clients.add(res);
    const heartbeat = setInterval(() => {
      try {
        res.write(': ping\n\n');
      } catch {
        clearInterval(heartbeat);
      }
    }, 15000);
    req.on('close', () => {
      clearInterval(heartbeat);
      clients.delete(res);
    });
    return;
  }

  if (url.pathname.startsWith('/files/')) {
    const rel = url.pathname.slice('/files/'.length);
    const file = resolveAllowed(rel);
    if (!file) {
      res.writeHead(403, { 'Content-Type': 'text/plain; charset=utf-8' });
      return res.end('Path tidak diizinkan');
    }
    return sendFile(res, file);
  }

  res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
  res.end('Tidak ditemukan');
});

server.listen(PORT, '127.0.0.1', () => {
  console.log(`Dashboard Langgananku: http://localhost:${PORT} (root: ${root})`);
});
