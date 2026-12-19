#!/usr/bin/env node
// Verifikasi PWA Langgananku lewat Chrome DevTools Protocol.
// Pakai: node tools/verify-pwa.mjs [baseUrl] [outDir]
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import { spawn, spawnSync } from 'node:child_process';
import { setTimeout as delay } from 'node:timers/promises';

const CHROME = 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';
const PORT = 9337;
const BASE = process.argv[2] || 'http://127.0.0.1:8090';
const OUT = path.resolve(process.argv[3] || '.builder/artifacts/pwa');
const PROFILE = path.join(process.env.TEMP || '.', `chrome-langgananku-pwa-${Date.now()}`);
fs.mkdirSync(OUT, { recursive: true });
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

function pngSize(buf) {
  if (buf.length < 24) return null;
  const sig = buf.subarray(0, 8).toString('hex');
  if (sig !== '89504e470d0a1a0a') return null;
  return { width: buf.readUInt32BE(16), height: buf.readUInt32BE(20) };
}

async function main() {
  const checks = [];
  const add = (name, ok, detail = '') => {
    checks.push({ name, ok, detail });
    console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? ' — ' + detail : ''}`);
  };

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

    const evaluate = async (expression) => {
      const { result, exceptionDetails } = await cdp.send('Runtime.evaluate', {
        expression,
        returnByValue: true,
        awaitPromise: true,
      });
      if (exceptionDetails) throw new Error(exceptionDetails.text || 'evaluasi gagal');
      return result.value;
    };

    const loaded = cdp.once('Page.loadEventFired');
    await cdp.send('Page.navigate', { url: `${BASE}/?demo=1#/` });
    await Promise.race([loaded, delay(15000)]);
    for (let i = 0; i < 80; i++) {
      const ok = await evaluate(
        "Boolean(document.querySelector('flt-glass-pane') || document.querySelector('flutter-view') || document.querySelector('flt-scene-host'))",
      );
      if (ok) break;
      await delay(250);
    }
    await delay(4500);

    // 1. DOM / meta tag iOS
    const dom = await evaluate(`(() => {
      const metas = {};
      for (const m of document.querySelectorAll('meta[name]')) {
        const n = m.getAttribute('name');
        if (/^(apple-|mobile-web-app|theme-color|description|viewport|application-name)/.test(n)) metas[n] = m.content;
      }
      const icons = [...document.querySelectorAll('link[rel="apple-touch-icon"], link[rel="icon"]')]
        .map((l) => ({ rel: l.getAttribute('rel'), sizes: l.getAttribute('sizes') || '', href: l.getAttribute('href') }));
      const splash = [...document.querySelectorAll('link[rel="apple-touch-startup-image"]')]
        .map((l) => ({ href: l.getAttribute('href'), media: l.getAttribute('media') || '' }));
      return {
        title: document.title,
        lang: document.documentElement.lang,
        manifestHref: document.querySelector('link[rel="manifest"]')?.href || null,
        metas, icons, splash,
        bodyBg: getComputedStyle(document.body).backgroundColor,
        flutterView: Boolean(document.querySelector('flt-glass-pane, flutter-view, flt-scene-host')),
      };
    })()`);

    add('Judul halaman = Langgananku', dom.title === 'Langgananku', dom.title);
    add('Bahasa dokumen = id', dom.lang === 'id', dom.lang);
    add('apple-mobile-web-app-capable = yes', dom.metas['apple-mobile-web-app-capable'] === 'yes');
    add('apple-mobile-web-app-status-bar-style = default', dom.metas['apple-mobile-web-app-status-bar-style'] === 'default', dom.metas['apple-mobile-web-app-status-bar-style']);
    add('apple-mobile-web-app-title = Langgananku', dom.metas['apple-mobile-web-app-title'] === 'Langgananku', dom.metas['apple-mobile-web-app-title']);
    add('mobile-web-app-capable = yes', dom.metas['mobile-web-app-capable'] === 'yes');
    add('theme-color = #0F172A', dom.metas['theme-color'] === '#0F172A', dom.metas['theme-color']);
    add('viewport ada', Boolean(dom.metas.viewport), dom.metas.viewport || '');
    add('apple-touch-icon 180x180 terpasang', dom.icons.some((i) => i.rel === 'apple-touch-icon' && i.sizes === '180x180' && i.href === 'icons/apple-touch-icon-180.png'));
    add('Splash screen iOS terdaftar', dom.splash.length >= 10, `${dom.splash.length} ukuran`);
    add('Aplikasi Flutter ter-render', dom.flutterView === true);

    // 2. Manifest via Chrome
    const manifestResult = await cdp.send('Page.getAppManifest');
    const manifest = manifestResult.data ? JSON.parse(manifestResult.data) : null;
    const manifestErrors = manifestResult.errors || [];
    add('Manifest terbaca Chrome', Boolean(manifest), manifestResult.url || '');
    add('Manifest tanpa error', manifestErrors.length === 0, JSON.stringify(manifestErrors));
    if (manifest) {
      add('manifest.name berisi Langgananku', /Langgananku/.test(manifest.name || ''), manifest.name);
      add('manifest.short_name = Langgananku', manifest.short_name === 'Langgananku', manifest.short_name);
      add('display = standalone', manifest.display === 'standalone', manifest.display);
      add('start_url memuat demo=1', /demo=1/.test(manifest.start_url || ''), manifest.start_url);
      add('background_color = #F5F7FB', manifest.background_color === '#F5F7FB', manifest.background_color);
      add('theme_color = #0F172A', manifest.theme_color === '#0F172A', manifest.theme_color);
    }

    // 3. Installability errors dari Chrome
    const inst = await cdp.send('Page.getInstallabilityErrors');
    const instErrors = inst.installabilityErrors || [];
    add('Chrome: tidak ada installability error', instErrors.length === 0, instErrors.map((e) => e.errorId + (e.errorArguments ? ':' + e.errorArguments.map((a) => a.name || a.value || '').join('/') : '')).join(', '));

    // 4. Cek semua ikon & splash bisa diakses + dimensi PNG benar
    const baseUrl = `${BASE}/`;
    if (manifest) {
      for (const icon of manifest.icons || []) {
        const url = new URL(icon.src, baseUrl).href;
        let ok = false;
        let detail = '';
        try {
          const res = await fetch(url);
          const buf = Buffer.from(await res.arrayBuffer());
          const size = pngSize(buf);
          ok = res.ok && Boolean(size) && `${size.width}x${size.height}` === icon.sizes;
          detail = `${icon.src} → HTTP ${res.status}, ${size ? size.width + 'x' + size.height : 'bukan PNG'}, ${buf.length} byte, purpose=${icon.purpose || 'any'}`;
        } catch (err) {
          detail = `${icon.src} → ${err.message}`;
        }
        add(`Ikon manifest ${icon.sizes} ${icon.purpose || 'any'}`, ok, detail);
      }
    }
    for (const icon of dom.icons) {
      const url = new URL(icon.href, baseUrl).href;
      const res = await fetch(url);
      const buf = Buffer.from(await res.arrayBuffer());
      const size = pngSize(buf);
      const expected = icon.sizes ? icon.sizes.split(' ')[0] : null;
      const dimOk = !expected || `${size?.width}x${size?.height}` === expected;
      add(`Ikon HTML ${icon.rel} ${icon.sizes || ''}`.trim(), res.ok && Boolean(size) && dimOk, `${icon.href} → ${size?.width}x${size?.height}, ${buf.length} byte`);
    }
    let splashOk = 0;
    for (const s of dom.splash) {
      const res = await fetch(new URL(s.href, baseUrl).href);
      const buf = Buffer.from(await res.arrayBuffer());
      const size = pngSize(buf);
      const m = /apple-splash-(\d+)-(\d+)\.png$/.exec(s.href);
      const dimOk = size && m && size.width === Number(m[1]) && size.height === Number(m[2]);
      if (res.ok && dimOk && /device-width: (\d+)px/.test(s.media) && s.media.includes(`device-width: ${m ? Math.round(Number(m[1]) / (/ratio: 3/.test(s.media) ? 3 : 2)) : 0}px`)) splashOk++;
      else console.log(`  splash bermasalah: ${s.href} → HTTP ${res.status}, ${size?.width}x${size?.height}`);
    }
    add('Semua splash screen valid (file + dimensi + media query)', splashOk === dom.splash.length, `${splashOk}/${dom.splash.length}`);

    // 5. Service worker: sejak Flutter 3.47 build web tidak lagi mendaftarkan service worker caching.
    // flutter_service_worker.js yang dihasilkan hanya worker pembersih yang meng-unregister SW lama.
    const sw = await evaluate(`(async () => {
      if (!('serviceWorker' in navigator)) return { supported: false, regs: [] };
      const regs = await navigator.serviceWorker.getRegistrations();
      return { supported: true, controller: Boolean(navigator.serviceWorker.controller), regs: regs.map((r) => ({ scope: r.scope, active: r.active ? r.active.scriptURL : null, state: r.active ? r.active.state : null })) };
    })()`);
    let swFile = { ok: false, status: 0, cleanup: false };
    try {
      const res = await fetch(`${baseUrl}flutter_service_worker.js`);
      const text = await res.text();
      swFile = { ok: res.ok, status: res.status, cleanup: /self\.registration\.unregister\(\)/.test(text) };
    } catch (err) {
      swFile.error = err.message;
    }
    add('flutter_service_worker.js tersedia (worker pembersih SW lama)', swFile.ok && swFile.cleanup, `HTTP ${swFile.status}, cleanup=${swFile.cleanup}`);
    add('Tidak ada service worker usang yang terdaftar', sw.supported && sw.regs.length === 0, `registrations=${sw.regs.length} (Flutter 3.47+ tidak memakai SW caching; installability tetap lolos)`);

    // 6. Tampilan tetap jalan (screenshot)
    const { data } = await cdp.send('Page.captureScreenshot', { format: 'png', fromSurface: true, captureBeyondViewport: false });
    fs.writeFileSync(path.join(OUT, 'pwa-beranda.png'), Buffer.from(data, 'base64'));

    const report = {
      at: new Date().toISOString(),
      base: BASE,
      manifest: manifest || null,
      dom,
      installabilityErrors: instErrors,
      serviceWorker: sw,
      checks,
      passed: checks.filter((c) => c.ok).length,
      failed: checks.filter((c) => !c.ok).length,
    };
    fs.writeFileSync(path.join(OUT, 'pwa-report.json'), JSON.stringify(report, null, 2));
    console.log(`\nRingkasan: ${report.passed} lulus, ${report.failed} gagal`);
    cdp.close();
    if (report.failed > 0) process.exitCode = 1;
  } finally {
    spawnSync('taskkill', ['/PID', String(chrome.pid), '/T', '/F'], { stdio: 'ignore' });
  }
}

main().catch((err) => {
  console.error('Gagal:', err.message);
  process.exit(1);
});
