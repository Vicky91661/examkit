// Opens a portal page in headless Chrome, sized and identified like a phone,
// and runs ExamKit's own page scripts on it (exported by plan_test.dart).
//
//   NODE_PATH=<dir with puppeteer-core> node check.js <scriptsDir> <outDir> <url> [step ...]
//
// Steps run in order after the page loads:
//   click:<text>        click the first link/button whose text contains <text>
//   css:<selector>      click an element
//   wait:<ms>           wait
//   waitfor:<selector>  wait until an element appears
//   js:<expression>     run JavaScript in the page (e.g. close a pop-up)
//   collect             run collect.js, write <outDir>/fields.json, screenshot
//   apply               apply <outDir>/plan.json, then collect again (fields2.json)
//   type:<label>=<text> type into the field labelled <label> like a person
//                       (checks that watch.js reports it)
// Nothing is ever submitted: steps only click what you name.
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer-core');

const [scriptsDir, outDir, url, ...steps] = process.argv.slice(2);
const read = (n) => fs.readFileSync(path.join(scriptsDir, n), 'utf8');
const CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const UA =
  'Mozilla/5.0 (Linux; Android 14; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) ' +
  'Version/4.0 Chrome/131.0.0.0 Mobile Safari/537.36';

(async () => {
  fs.mkdirSync(outDir, { recursive: true });
  const browser = await puppeteer.launch({ executablePath: CHROME, headless: true, args: ['--no-first-run'] });
  const page = await browser.newPage();
  await page.setUserAgent(UA);
  await page.setViewport({ width: 412, height: 915, deviceScaleFactor: 1, isMobile: true, hasTouch: true });
  // Stand-in for the app's JavaScript channel.
  await page.evaluateOnNewDocument(() => {
    window.__ekMsgs = [];
    window.ExamKitWatch = { postMessage: (s) => window.__ekMsgs.push(s) };
  });
  const log = (...a) => console.log(...a);
  page.on('dialog', (d) => { log('dialog:', d.message()); d.dismiss(); });

  let shot = 0;
  const snap = async (name) => {
    const f = path.join(outDir, `${String(++shot).padStart(2, '0')}-${name}.png`);
    await page.screenshot({ path: f, fullPage: true });
    log('screenshot', f);
  };
  // Same protocol as the app: start the script, then poll for its result.
  const runAsync = async (src) => {
    await page.evaluate(src);
    for (let i = 0; i < 150; i++) {
      await new Promise((r) => setTimeout(r, 100));
      const res = await page.evaluate(read('result.js'));
      if (res) {
        const r = JSON.parse(res);
        if ('err' in r) throw new Error(r.err);
        return r.ok;
      }
    }
    throw new Error('timeout');
  };
  const collect = async (file) => {
    const fields = JSON.parse(await runAsync(read('collect.js')));
    fs.writeFileSync(path.join(outDir, file), JSON.stringify(fields, null, 1));
    await page.evaluate((j) => { window.__ekLastFields = j; }, JSON.stringify(fields));
    log(`${file}: ${fields.length} fields`);
    return fields;
  };

  try {
    await page.goto(url, { waitUntil: 'networkidle2', timeout: 60000 });
  } catch (e) {
    log('load:', e.message);
  }
  log('at', page.url(), '|', await page.title());
  await page.evaluate(read('watch.js')).catch((e) => log('watch:', e.message));

  for (const step of steps) {
    const [kind, ...rest] = step.split(':');
    const arg = rest.join(':');
    try {
      if (kind === 'click') {
        const handle = await page.evaluateHandle((t) => {
          const els = [...document.querySelectorAll('a, button, input[type=button], input[type=submit], [role=button], li, span, div')];
          const want = t.toLowerCase();
          // Smallest element whose own text contains it.
          return els
            .filter((e) => (e.innerText || e.value || '').toLowerCase().includes(want) && e.offsetParent !== null)
            .sort((a, b) => (a.innerText || '').length - (b.innerText || '').length)[0] || null;
        }, arg);
        const el = handle.asElement();
        if (!el) { log(`click: "${arg}" not found`); continue; }
        const nav = page.waitForNavigation({ waitUntil: 'networkidle2', timeout: 20000 }).catch(() => null);
        const popup = new Promise((r) => browser.once('targetcreated', (t) => r(t))).then((t) => t.page());
        await el.click();
        const opened = await Promise.race([popup, new Promise((r) => setTimeout(() => r(null), 3000))]);
        if (opened) {
          log('opened new tab:', opened.url());
        }
        await nav;
        log(`clicked "${arg}" -> ${page.url()}`);
        await page.evaluate(read('watch.js')).catch(() => {});
      } else if (kind === 'goto') {
        await page.goto(arg, { waitUntil: 'networkidle2', timeout: 60000 }).catch((e) => log('goto:', e.message));
        log('at', page.url());
        await page.evaluate(read('watch.js')).catch(() => {});
      } else if (kind === 'js') {
        const nav = page.waitForNavigation({ waitUntil: 'networkidle2', timeout: 15000 }).catch(() => null);
        log('js ->', await page.evaluate(arg));
        if (/submit|click/.test(arg)) await nav;
      } else if (kind === 'waitfor') {
        await page.waitForSelector(arg, { timeout: 20000 });
      } else if (kind === 'css') {
        await page.waitForSelector(arg, { timeout: 20000 });
        await page.click(arg);
        await new Promise((r) => setTimeout(r, 1500));
      } else if (kind === 'wait') {
        await new Promise((r) => setTimeout(r, Number(arg)));
      } else if (kind === 'collect') {
        await collect('fields.json');
        await snap('page');
      } else if (kind === 'apply') {
        const plan = fs.readFileSync(path.join(outDir, 'plan.json'), 'utf8');
        const n = await runAsync(read('apply.js').replace('[{"__plan__":1}]', plan));
        log(`applied ${n} of ${JSON.parse(plan).length}`);
        await new Promise((r) => setTimeout(r, 1500));
        await collect('fields2.json');
        await snap('filled');
        const problems = await page.evaluate(() => {
          const bad = [...document.querySelectorAll('[data-examkit-id].ng-invalid, [data-examkit-id][aria-invalid=true], [data-examkit-id]:invalid')]
            .map((e) => e.getAttribute('data-examkit-id'));
          const errs = [...document.querySelectorAll('mat-error, .invalid-feedback, .text-danger, .error, .field-validation-error, label.error')]
            .filter((e) => e.offsetParent !== null && e.innerText.trim())
            .map((e) => e.innerText.trim().slice(0, 80));
          return { invalid: bad, messages: [...new Set(errs)] };
        });
        log('page says invalid:', JSON.stringify(problems));
        const msgs = await page.evaluate(() => window.__ekMsgs.splice(0));
        log(`watch messages after ExamKit's own fill: ${msgs.filter((m) => m.includes('"answer"')).length} answers, ` +
            `${msgs.filter((m) => m.includes('"dom"')).length} dom`);
      } else if (kind === 'type') {
        const [label, text] = arg.split('=');
        const ref = await page.evaluate((src, l) => {
          const f = JSON.parse(window.__ekLastFields || '[]').find((x) => x.label.toLowerCase().includes(l.toLowerCase()) && x.tag !== 'radio');
          return f ? f.ref : null;
        }, '', label).catch(() => null);
        log('type ref', ref);
        if (ref) {
          await page.type(`[data-examkit-id="${ref}"]`, text, { delay: 20 });
          await page.keyboard.press('Tab');
          await new Promise((r) => setTimeout(r, 300));
          const msgs = await page.evaluate(() => window.__ekMsgs.splice(0));
          log('watch reported:', msgs.filter((m) => m.includes('"answer"')));
        }
      }
    } catch (e) {
      log(`step ${step} failed:`, e.message);
    }
  }
  const links = await page.evaluate(() =>
    [...document.querySelectorAll('a')]
      .map((a) => `${(a.innerText || '').trim().replace(/\s+/g, ' ').slice(0, 70)} -> ${a.href}`)
      .filter((s) => /regist|apply|otr|login|candidate|new user|sign ?up|पंजीकरण|आवेदन/i.test(s))
      .slice(0, 40));
  fs.writeFileSync(path.join(outDir, 'links.txt'), links.join('\n'));
  log(`links.txt: ${links.length} registration/apply links`);
  await browser.close();
})();
