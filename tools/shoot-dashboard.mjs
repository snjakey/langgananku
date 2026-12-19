#!/usr/bin/env node
// Screenshot dashboard beserta tab tertentu lewat Chrome DevTools Protocol.
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import { spawn, spawnSync } from 'node:child_process';
import { setTimeout as delay } from 'node:timers/promises';

const CHROME = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const PORT = 9334;
const URL_BASE = process.env.DASH_URL || 'http://127.0.0.1:4000';
const OUT_DIR = path.resolve(process.argv[2] || '.builder/artifacts');
const PROFILE = path.join(process.env.TEMP || '.', `chrome-langgananku-dashboard-${Date.now()}`);

fs.mkdirSync(OUT_DIR, { recursive: true });
fs.mkdirSync(PROFILE, { recursive: true });

const getJson = (url) =>
  new Promise((resolve, reject) => {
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

async function waitForDevtools() {
  for (let i = 0; i < 80; i++) {
    try {
      return await getJson(`http://127.0.0.1:${PORT}/json/version`);
    } catch {
      await delay(250);
    }
  }
  throw new Error('DevTools tidak siap');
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
      for (const fn of this.handlers.get(msg.method) || []) fn(msg.params);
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
    const cdp = new Cdp(page.webSocketDebuggerUrl);
    await cdp.send('Page.enable');
    await cdp.send('Runtime.enable');
    await cdp.send('Emulation.setDeviceMetricsOverride', {
      width: 1440,
      height: 1100,
      deviceScaleFactor: 1,
      mobile: false,
    });

    const loaded = cdp.once('Page.loadEventFired');
    await cdp.send('Page.navigate', { url: `${URL_BASE}/` });
    await Promise.race([loaded, delay(8000)]);
    await delay(3500);

    const capture = async (name) => {
      const { data } = await cdp.send('Page.captureScreenshot', {
        format: 'png',
        fromSurface: true,
        captureBeyondViewport: false,
      });
      const file = path.join(OUT_DIR, `${name}.png`);
      fs.writeFileSync(file, Buffer.from(data, 'base64'));
      console.log(`OK ${name}: ${file}`);
    };

    await capture('dashboard');

    await cdp.send('Runtime.evaluate', {
      expression: "document.querySelector('[data-tab=\"bandingkan\"]').click()",
    });
    await delay(4000);
    await capture('dashboard-bandingkan');

    await cdp.send('Runtime.evaluate', {
      expression: "document.querySelector('[data-tab=\"tes\"]').click()",
    });
    await delay(1200);
    await capture('dashboard-tes');

    cdp.close();
  } finally {
    spawnSync('taskkill', ['/PID', String(chrome.pid), '/T', '/F'], { stdio: 'ignore' });
  }
}

main().catch((err) => {
  console.error('Gagal:', err.message);
  process.exit(1);
});
