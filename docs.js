// ip.audvy.me API docs: language picker, live request, copy buttons, starfield.
(() => {
  const API_URL = 'https://ip.audvy.me/api/json';
  const QUICK_PICKS = ['csharp', 'python', 'javascript', 'typescript', 'java', 'go', 'rust', 'php', 'kotlin', 'swift', 'bash'];
  const STORAGE_KEY = 'ip-api-docs:language';
  const examples = window.IP_API_EXAMPLES || [];
  const byId = new Map(examples.map((e) => [e.id, e]));

  const $ = (id) => document.getElementById(id);
  const select = $('language');
  const quick = $('quick');
  const codeEl = $('example-code');

  const storage = {
    get() { try { return localStorage.getItem(STORAGE_KEY); } catch { return null; } },
    set(v) { try { localStorage.setItem(STORAGE_KEY, v); } catch { /* private mode etc. */ } },
  };

  const highlight = (el) => {
    if (window.Prism) window.Prism.highlightElement(el);
  };

  // ---- Toast + copy ---------------------------------------------------------
  const toast = document.querySelector('.toast');
  let toastTimer = 0;
  const say = (text) => {
    toast.textContent = text;
    toast.classList.add('show');
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => toast.classList.remove('show'), 1600);
  };
  const copy = async (text) => {
    try {
      await navigator.clipboard.writeText(text);
      say('Copied to clipboard');
    } catch {
      say('Copy failed. Select the text instead.');
    }
  };
  document.addEventListener('click', (event) => {
    const button = event.target.closest('[data-copy], [data-copy-target]');
    if (!button) return;
    const text = button.dataset.copy ?? $(button.dataset.copyTarget)?.textContent ?? '';
    copy(text);
  });

  // ---- Language picker -----------------------------------------------------
  function buildPicker() {
    const groups = new Map();
    for (const example of examples) {
      if (!groups.has(example.group)) {
        const optgroup = document.createElement('optgroup');
        optgroup.label = example.group;
        groups.set(example.group, optgroup);
        select.appendChild(optgroup);
      }
      groups.get(example.group).appendChild(new Option(example.name, example.id));
    }
    $('language-count').textContent = `${examples.length} languages`;

    for (const id of QUICK_PICKS) {
      const example = byId.get(id);
      if (!example) continue;
      const button = document.createElement('button');
      button.type = 'button';
      button.dataset.lang = id;
      button.textContent = example.name.replace(' (Browser)', '').replace(' (curl + jq)', '');
      button.setAttribute('aria-pressed', 'false');
      button.addEventListener('click', () => show(id, true));
      quick.appendChild(button);
    }

    select.addEventListener('change', () => show(select.value, true));
    window.addEventListener('hashchange', () => {
      const id = langFromHash();
      if (id) show(id, false);
    });
  }

  function langFromHash() {
    const match = location.hash.match(/^#lang=([\w-]+)$/);
    return match && byId.has(match[1]) ? match[1] : null;
  }

  function show(id, remember) {
    const example = byId.get(id) || examples[0];
    if (!example) return;

    select.value = example.id;
    for (const button of quick.querySelectorAll('button')) {
      button.setAttribute('aria-pressed', String(button.dataset.lang === example.id));
    }
    $('example-file').textContent = `${example.filename} · ${example.name}`;

    const info = $('example-info');
    info.replaceChildren();
    if (example.install) {
      const install = document.createElement('span');
      install.className = 'install';
      const cmd = document.createElement('span');
      cmd.textContent = example.install;
      const button = document.createElement('button');
      button.type = 'button';
      button.className = 'button small';
      button.textContent = 'Copy';
      button.dataset.copy = example.install;
      install.append(cmd, button);
      info.appendChild(install);
    }
    if (example.note) {
      const note = document.createElement('span');
      note.textContent = example.note;
      info.appendChild(note);
    }

    codeEl.className = `language-${example.prism}`;
    codeEl.textContent = example.code;
    highlight(codeEl);

    if (remember) {
      storage.set(example.id);
      history.replaceState(null, '', `#lang=${example.id}`);
    }
  }

  // ---- Nav underline: "Code examples" while the examples section is in view --
  const nav = document.querySelector('nav');
  const docsLink = nav?.querySelector('a[aria-current="page"]');
  const examplesLink = nav?.querySelector('a[href="#examples"]');
  const examplesSection = $('examples');
  if (docsLink && examplesLink && examplesSection) {
    let current = null;
    let lockedUntil = 0;
    const setCurrent = (link) => {
      if (link === current) return;
      current = link;
      docsLink.toggleAttribute('aria-current', link === docsLink);
      if (link === docsLink) docsLink.setAttribute('aria-current', 'page');
      examplesLink.toggleAttribute('aria-current', link === examplesLink);
      if (link === examplesLink) examplesLink.setAttribute('aria-current', 'location');
    };
    const spy = () => {
      if (Date.now() < lockedUntil) return;
      const line = window.innerHeight * 0.35;
      const box = examplesSection.getBoundingClientRect();
      setCurrent(box.top <= line && box.bottom > line ? examplesLink : docsLink);
    };
    // Any link to #examples (header or "Code examples" button) underlines Examples right away,
    // and the scroll spy pauses while the smooth scroll is still travelling.
    document.querySelectorAll('a[href="#examples"]').forEach((a) =>
      a.addEventListener('click', () => {
        setCurrent(examplesLink);
        lockedUntil = Date.now() + 1200;
      }));
    docsLink.addEventListener('click', (event) => {
      // Already on the docs page: scroll to the top instead of reloading.
      if (location.pathname.replace(/\/$/, '').endsWith('/api')) {
        event.preventDefault();
        lockedUntil = 0;
        setCurrent(docsLink);
        window.scrollTo({ top: 0, behavior: 'smooth' });
      }
    });
    addEventListener('scroll', spy, { passive: true });
    addEventListener('scrollend', () => { lockedUntil = 0; spy(); });
    addEventListener('resize', spy, { passive: true });
    spy();
  }

  // ---- Live request: runs on page load, and again from the button --------
  const send = $('send');
  async function sendRequest() {
    const body = $('response-body');
    const meta = $('response-meta');
    send.disabled = true;
    send.textContent = 'Sending…';
    $('response-title').textContent = 'Your response · loading…';
    meta.className = 'panel-meta';
    meta.textContent = '';
    const started = performance.now();
    try {
      const response = await fetch(API_URL, { cache: 'no-store', signal: AbortSignal.timeout(15000) });
      const data = await response.json();
      const ms = Math.round(performance.now() - started);
      $('response-title').textContent = `Your response · ${response.status} ${response.statusText || (response.ok ? 'OK' : '')}`.trim();
      meta.textContent = `${ms} ms`;
      meta.classList.add(response.ok ? 'ok' : 'err');
      body.textContent = JSON.stringify(data, null, 2);
    } catch (error) {
      $('response-title').textContent = 'Request failed';
      meta.textContent = 'error';
      meta.classList.add('err');
      body.textContent = `// ${error.name === 'TimeoutError' ? 'The request timed out.' : error.message}\n// Try again, or open ${API_URL} directly.`;
    } finally {
      highlight(body);
      send.disabled = false;
      send.textContent = 'Send again';
    }
  }
  send.addEventListener('click', sendRequest);

  // ---- Starfield (same as audvy.me) ---------------------------------------
  const canvas = document.querySelector('.starfield');
  const drawStars = () => {
    const w = canvas.clientWidth, h = canvas.clientHeight, scale = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = Math.round(w * scale);
    canvas.height = Math.round(h * scale);
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    ctx.setTransform(scale, 0, 0, scale, 0, 0);
    let seed = 2411;
    const rnd = () => ((seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0) / 4294967296);
    for (let y = 0; y < h; y += 64) {
      for (let x = 0; x < w; x += 69) {
        if (rnd() < 0.2) continue;
        const px = x + 5 + rnd() * 59, py = y + 5 + rnd() * 54, bright = rnd() > 0.9;
        ctx.fillStyle = `rgba(255,255,255,${bright ? 0.64 : 0.24 + rnd() * 0.27})`;
        ctx.beginPath();
        ctx.arc(px, py, bright ? 1 : 0.44 + rnd() * 0.31, 0, 2 * Math.PI);
        ctx.fill();
      }
    }
  };
  addEventListener('resize', drawStars, { passive: true });
  drawStars();

  // ---- Init ----------------------------------------------------------------
  sendRequest();
  if (!examples.length) {
    codeEl.textContent = '// Examples failed to load. Please refresh the page.';
    return;
  }
  buildPicker();
  show(langFromHash() || (byId.has(storage.get()) ? storage.get() : 'csharp'), false);
  document.querySelectorAll('pre code[class*="language-"]:not(#example-code)').forEach(highlight);
})();
