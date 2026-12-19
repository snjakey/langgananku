#!/usr/bin/env node
// Screenshot build web Flutter lewat Chrome DevTools Protocol (tanpa dependensi).
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import { spawn, spawnSync } from 'node:child_process';
import { setTimeout as delay } from 'node:timers/promises';

const CHROME = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const PORT = 9333;
const BASE = process.env.WEB_URL || 'http://127.0.0.1:8080';
const OUT = path.resolve(process.argv[2] || '.builder/artifacts/build/web');
const PROFILE = path.join(process.env.TEMP || '.', `chrome-langgananku-shots-${Date.now()}`);

fs.mkdirSync(OUT, { recursive: true });
fs.mkdirSync(PROFILE, { recursive: true });

function getJson(url) {
  return new Promise((resolve, reject) => {
    http
      .get(url, (res) => {
        let body = '';
        res.on('data', (c) => (body += c));
        res.on('end', () => {
          try {
            resolve(JSON.parse(body));
          } catch (err) {
            reject(err);
          }
        });
      })
      .on('error', reject);
  });
}

async function waitForDevtools() {
  for (let i = 0; i < 80; i++) {
    try {
      return await getJson(`http://127.0.0.1:${PORT}/json/version`);
    } catch {
      await delay(250);
    }
  }
  throw new Error('Chrome DevTools tidak siap');
}

class Cdp {
  constructor(url) {
    this.ws = new WebSocket(url);
    this.nextId = 1;
    this.pending = new Map();
    this.handlers = new Map();
    this.ready = new Promise((resolve, reject) => {
      this.ws.onopen = resolve;
      this.ws.onerror = reject;
    });
    this.ws.onmessage = (event) => {
      const msg = JSON.parse(event.data);
      if (msg.id && this.pending.has(msg.id)) {
        const { resolve, reject } = this.pending.get(msg.id);
        this.pending.delete(msg.id);
        if (msg.error) reject(new Error(msg.error.message));
        else resolve(msg.result);
        return;
      }
      const list = this.handlers.get(msg.method) || [];
      for (const fn of list) fn(msg.params);
    };
  }
  async send(method, params = {}) {
    await this.ready;
    const id = this.nextId++;
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      this.ws.send(JSON.stringify({ id, method, params }));
    });
  }
  once(method) {
    return new Promise((resolve) => {
      const fn = (params) => {
        this.handlers.set(method, (this.handlers.get(method) || []).filter((x) => x !== fn));
        resolve(params);
      };
      this.handlers.set(method, [...(this.handlers.get(method) || []), fn]);
    });
  }
  close() {
    this.ws.close();
  }
}

async function main() {
  const chrome = spawn(
    CHROME,
    [
      '--headless=new',
      '--disable-gpu',
      '--hide-scrollbars',
      '--no-first-run',
      '--no-default-browser-check',
      '--enable-unsafe-swiftshader',
      `--remote-debugging-port=${PORT}`,
      `--user-data-dir=${PROFILE}`,
      'about:blank',
    ],
    { stdio: 'ignore' },
  );

  try {
    await waitForDevtools();
    const targets = await getJson(`http://127.0.0.1:${PORT}/json/list`);
    const page = targets.find((t) => t.type === 'page');
    if (!page) throw new Error('Target page tidak ditemukan');

    const cdp = new Cdp(page.webSocketDebuggerUrl);
    await cdp.send('Page.enable');
    await cdp.send('Runtime.enable');
    await cdp.send('Emulation.setDeviceMetricsOverride', {
      width: 390,
      height: 844,
      deviceScaleFactor: 2,
      mobile: true,
      screenWidth: 390,
      screenHeight: 844,
    });

    async function load(url) {
      const loaded = cdp.once('Page.loadEventFired');
      await cdp.send('Page.navigate', { url });
      await Promise.race([loaded, delay(12000)]);
      // Tunggu Flutter memasang glass pane dan animasi awal selesai.
      for (let i = 0; i < 40; i++) {
        const { result } = await cdp.send('Runtime.evaluate', {
          expression:
            "Boolean(document.querySelector('flt-glass-pane') || document.querySelector('flutter-view') || document.querySelector('flt-scene-host'))",
          returnByValue: true,
        });
        if (result.value) break;
        await delay(250);
      }
      await delay(2500);
    }

    async function shot(name) {
      const { data } = await cdp.send('Page.captureScreenshot', {
        format: 'png',
        fromSurface: true,
        captureBeyondViewport: false,
      });
      const file = path.join(OUT, `${name}.png`);
      fs.writeFileSync(file, Buffer.from(data, 'base64'));
      console.log(`OK ${name}: ${file}`);
    }

    const shots = [
      ['home', `${BASE}/?demo=1&shot=home#/`],
      ['form', `${BASE}/?demo=1&shot=form#/add`],
      ['detail', `${BASE}/?demo=1&shot=detail#/detail/netflix`],
    ];

    for (const [name, url] of shots) {
      await load(url);
      await shot(name);
    }

    // Beranda kosong: hapus data lokal lalu buka tanpa demo.
    await cdp.send('Runtime.evaluate', { expression: 'localStorage.clear()' });
    await load(`${BASE}/?shot=empty#/`);
    await shot('empty');

    cdp.close();
  } finally {
    spawnSync('taskkill', ['/PID', String(chrome.pid), '/T', '/F'], { stdio: 'ignore' });
  }
}

main().catch((err) => {
  console.error('Gagal:', err.message);
  process.exit(1);
});
