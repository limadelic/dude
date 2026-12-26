let theme = location.search.slice(1)
try { if (!['matrix', 'classic'].includes(theme)) theme = localStorage.getItem('book_theme') } catch (e) {}
if (theme === 'matrix') document.documentElement.dataset.theme = 'matrix'
if (theme === 'classic') delete document.documentElement.dataset.theme
document.addEventListener('DOMContentLoaded', () => {
try {
(() => {
  const list = document.querySelector('#drawer_panel .list:not(.hits)');
  const node = (tag, value, cls) => {
    const out = document.createElement(tag);
    if (value != null) out.textContent = value;
    if (cls) out.className = cls;
    return out;
  };
  const text = (row, selector) => row.querySelector(selector)?.textContent;
  const target = row => row.querySelector('a')?.getAttribute('href') ?? '';
  const linked = (href, nodes) => {
    if (!href.startsWith('#')) return nodes;
    const a = node('a');
    a.setAttribute('href', href);
    a.append(...nodes);
    return [a];
  };
  let group = null;
  let ul = null;
  for (const row of document.querySelectorAll('#book .contents li')) {
    if (row.classList.contains('part')) {
      group = node('section', null, 'group');
      const h2 = node('h2');
      const name = text(row, 'span.name') ?? '';
      const href = target(row);
      if (href.startsWith('#')) h2.append(linked(href, [name])[0]);
      else h2.textContent = name;
      group.append(h2);
      ul = null;
      list.append(group);
    } else if (group && row.classList.contains('pattern')) {
      ul ??= group.appendChild(node('ul'));
      const item = node('li', null, row.className);
      if (row.dataset.id) item.dataset.id = row.dataset.id;
      const chapter = text(row, 'span.chapter');
      if (chapter != null) item.append(node('span', chapter, 'chapter'));
      const nodes = [node('span', text(row, 'span.name') ?? '', 'name')];
      const number = text(row, 'span.number');
      if (number != null) nodes.push(node('span', number, 'number'));
      item.append(...linked(target(row), nodes));
      ul.append(item);
    }
  }
})();
} catch (e) {
  console.error(e);
}
try {
(() => {
  const book = document.getElementById('book');
  const pages = [...book.querySelectorAll(':scope > .page')];
  const phone = matchMedia('(max-width: 700px)');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  let starts = [];
  let current = 0;
  let shown = null;
  let anims = [];
  let asked = null;
  let down = null;
  let touch = null;

  const rootStyle = () => getComputedStyle(document.documentElement);
  const rail = () => parseFloat(rootStyle().getPropertyValue('--rail'));
  const isLeft = i => pages[i].classList.contains('left');
  const isRight = i => pages[i].classList.contains('right');

  function layout() {
    starts = phone.matches
      ? pages.flatMap((p, i) => (p.classList.contains('blank') || p.classList.contains('endpaper') ? [] : [i]))
      : pages.flatMap((p, i) => (i && isRight(i) && isLeft(i - 1) ? [] : [i]));
  }

  const opening = () => starts.filter(s => s <= current).length - 1;

  const timing = { duration: 700, easing: 'ease-in-out', fill: 'both' };
  const covered = p => p.classList.contains('cover') || p.classList.contains('back');

  function settle() {
    anims.forEach(a => a.cancel());
    anims = [];
    book.classList.remove('turning');
    pages.forEach(p => {
      p.classList.remove('was', 'leaf');
      p.inert = false;
    });
  }

  function spin(page, from, to) {
    page.classList.add('leaf');
    const face = (deg, opacity, offset) => ({ transform: `perspective(2400px) rotateY(${deg}deg)`, opacity, offset });
    const mid = (from + to) / 2;
    const first = from === 0 ? 1 : 0;
    anims.push(page.animate(
      phone.matches
        ? [face(from, 1, 0), face(to, 1, 1)]
        : [face(from, first, 0), face(mid, first, 0.5), face(mid, 1 - first, 0.5), face(to, 1 - first, 1)],
      timing
    ));
  }

  function rim(old, next) {
    const [from, to] = old.some(covered) ? ['inset(0)', 'inset(-60px)'] : ['inset(-60px)', 'inset(0)'];
    [...old, ...next]
      .filter(p => !p.classList.contains('leaf'))
      .forEach(p => anims.push(p.animate([{ clipPath: from }, { clipPath: to }], timing)));
  }

  const matrix = () => document.documentElement.dataset.theme === 'matrix';

  function turnLeaf(old, next, forward) {
    old.forEach(p => {
      p.classList.add('was');
      p.inert = true;
    });
    if (phone.matches) {
      if (forward) spin(old[0], 0, -90);
      else spin(next[0], -90, 0);
    } else if (forward) {
      spin(old.at(-1), 0, -180);
      spin(next[0], 180, 0);
    } else {
      spin(old[0], 0, 180);
      spin(next.at(-1), -180, 0);
    }
    if (!phone.matches && [...old, ...next].some(covered)) rim(old, next);
  }

  function spinPages(old, next, forward) {
    book.classList.add('turning');
    next.forEach(p => (p.inert = true));
    turnLeaf(old, next, forward);
    Promise.all(anims.map(a => a.finished)).then(settle, () => {});
  }

  const over = el => el.scrollHeight > el.clientHeight + 1 || el.scrollWidth > el.clientWidth + 1;

  function narrow(pre) {
    pre.style.cssText = '';
    if (!phone.matches || pre.scrollWidth <= pre.clientWidth) return;
    const size = parseFloat(getComputedStyle(pre).fontSize) * pre.clientWidth / pre.scrollWidth;
    pre.style.fontSize = `${Math.max(9, Math.floor(size * 10) / 10)}px`;
    if (pre.scrollWidth > pre.clientWidth) pre.style.whiteSpace = 'pre-wrap';
  }

  function fit(page) {
    const text = page.querySelector(':scope > .text');
    if (!text || covered(page)) return;
    text.style.fontSize = '';
    text.querySelectorAll('pre').forEach(narrow);
    if (!phone.matches) return;
    for (let size = 16.5; size >= 13 && over(text); size -= 0.5) text.style.fontSize = `${size}px`;
  }

  const ends = (a, b) => a === 0 && b === starts.at(-1);
  const loops = (a, b) => phone.matches && (ends(a, b) || ends(b, a));
  const ahead = (from, to) => (loops(from, to) ? to < from : to > from);

  function paint(animate) {
    const k = opening();
    const start = starts[k];
    const end = phone.matches ? start + 1 : (starts[k + 1] ?? pages.length);
    const old = pages.filter(p => p.classList.contains('open'));
    const next = pages.slice(start, end);
    const from = shown;
    current = start;
    shown = start;
    settle();
    pages.forEach((p, i) => p.classList.toggle('open', i >= start && i < end));
    next.forEach(fit);
    if (animate && from !== null && from !== start && !calm.matches) spinPages(old, next, ahead(from, start));
    document.dispatchEvent(new Event('opened'));
  }

  function sync(method) {
    const hash = '#' + (asked ?? pages.slice(current).find(p => p.id).id);
    if (location.hash !== hash) history[method](null, '', hash);
  }

  function show(hash, animate) {
    const id = hash.slice(1);
    const el = document.getElementById(id);
    const page = pages.find(p => p === el || p.contains(el));
    asked = page ? id : null;
    current = page ? pages.indexOf(page) : 0;
    paint(animate);
    if (page && page !== el) page.querySelector('.text').scrollTop = el.offsetTop;
  }

  function go(k) {
    if (k < 0 || k >= starts.length || k === opening()) return;
    asked = null;
    current = starts[k];
    paint(true);
    sync('pushState');
  }

  const turn = d => go((opening() + d + starts.length) % starts.length);

  function jump(hash) {
    show(hash, true);
    sync('pushState');
  }

  const step = { ArrowRight: 1, PageDown: 1, ' ': 1, ArrowLeft: -1, PageUp: -1 };

  book.classList.add('bound');
  layout();
  show(location.hash, false);
  sync('replaceState');

  phone.addEventListener('change', () => {
    layout();
    show(location.hash, false);
    sync('replaceState');
  });

  addEventListener('resize', () => pages.filter(p => p.classList.contains('open')).forEach(fit));

  window.addEventListener('popstate', () => show(location.hash, !matrix()));
  document.addEventListener('themed', () => matrix() || show(location.hash, false));

  book.addEventListener('pointerdown', e => {
    down = { x: e.clientX, y: e.clientY, selected: !getSelection().isCollapsed };
  });

  document.addEventListener('click', e => {
    const inBook = book.contains(e.target);
    const moved = down && Math.hypot(e.clientX - down.x, e.clientY - down.y) > 8;
    const selected = down?.selected;
    down = null;
    if (inBook && (moved || selected || !getSelection().isCollapsed)) return;
    const link = e.target.closest('a');
    if (link) {
      const href = link.getAttribute('href') || '';
      if (href.startsWith('#') && !(e.metaKey || e.ctrlKey || e.shiftKey || e.button)) {
        e.preventDefault();
        jump(href);
      }
      return;
    }
    if (!inBook || e.clientX < rail()) return;
    turn(e.clientX < innerWidth / 2 ? -1 : 1);
  });

  book.addEventListener('touchstart', e => {
    const t = e.changedTouches[0];
    touch = { x: t.clientX, y: t.clientY, pre: e.target.closest('pre') };
  }, { passive: true });

  book.addEventListener('touchend', e => {
    if (!touch) return;
    const t = e.changedTouches[0];
    const dx = t.clientX - touch.x;
    const dy = t.clientY - touch.y;
    const wide = touch.pre?.scrollWidth > touch.pre?.clientWidth;
    touch = null;
    if (wide || Math.abs(dx) < 50 || Math.abs(dx) < 2 * Math.abs(dy)) return;
    e.preventDefault();
    turn(dx < 0 ? 1 : -1);
  }, { passive: false });

  addEventListener('keydown', e => {
    if (e.metaKey || e.ctrlKey || e.altKey || matrix() || (e.key === ' ' && e.target.closest('.themes'))) return;
    if (e.key in step) turn(step[e.key]);
    else if (e.key === 'Home') go(0);
    else if (e.key === 'End') go(starts.length - 1);
    else return;
    e.preventDefault();
  });
})();
} catch (e) {
  console.error(e);
}
const finder = (() => {
  const fold = text => text.toLowerCase().replace(/’/g, "'");
  const tidy = text => fold(text).split(/\s+/).filter(Boolean).join(' ');

  function split(text, word) {
    const at = fold(text).indexOf(word);
    if (at < 0) return { before: text, hit: '', after: '' };
    const from = at > 24 ? text.lastIndexOf(' ', at - 12) + 1 : 0;
    return { before: (from ? '… ' : '') + text.slice(from, at), hit: text.slice(at, at + word.length), after: text.slice(at + word.length) };
  }

  function hits(pages, query) {
    const word = tidy(query);
    if (!word) return [];
    const has = text => fold(text).includes(word);
    const result = (page, line = '') => ({ ...page, title: split(page.name, word), line: split(line, word) });
    const named = pages.filter(p => p.id === p.chapter && has(p.name));
    const told = pages.filter(p => !named.includes(p) && p.lines.some(has));
    return [...named.map(p => result(p, p.lines.find(has) ?? p.lines[0])), ...told.map(p => result(p, p.lines.find(has)))];
  }

  function show(part, className) {
    const el = document.createElement('span');
    el.className = className;
    el.append(part.before);
    if (part.hit) el.append(Object.assign(document.createElement('mark'), { textContent: part.hit }));
    el.append(part.after);
    return el;
  }

  const none = query => `No page has “${query.trim()}”.`;

  function find(query) {
    const index = document.getElementById('search_index');
    const list = hits(index ? JSON.parse(index.textContent) : [], query);
    const count = list.length === 1 ? '1 result' : `${list.length} results`;
    document.getElementById('found').textContent = tidy(query) ? (list.length ? count : none(query)) : '';
    return list;
  }

  return { hits, find, show, none, blank: query => !tidy(query) };
})();
try {
(() => {
  const aside = document.getElementById('drawer');
  const button = aside.querySelector('.menu');
  const panel = document.getElementById('drawer_panel');
  const scrim = aside.querySelector('.scrim');
  const glass = aside.querySelector('.find');
  const field = document.getElementById('search');
  const list = panel.querySelector('.list');
  const hits = panel.querySelector('.hits');
  const isOpen = () => aside.classList.contains('open');

  function mark() {
    const pages = [...document.querySelectorAll('#book > .page')];
    const at = pages.findIndex(p => p.classList.contains('open'));
    const end = pages.indexOf(document.getElementById(panel.dataset.end));
    const links = [...panel.querySelectorAll('.group a')];
    const past = at >= end ? [] : links.filter(a => pages.indexOf(document.getElementById(a.hash.slice(1))) <= at);
    links.forEach(a => a.removeAttribute('aria-current'));
    past.at(-1)?.setAttribute('aria-current', 'page');
  }

  function item(hit) {
    const a = Object.assign(document.createElement('a'), { href: '#' + hit.id });
    const top = document.createElement('span');
    top.className = 'top';
    top.append(finder.show(hit.title, 'name'), Object.assign(document.createElement('span'), { className: 'number', textContent: hit.number }));
    a.append(top, finder.show(hit.line, 'line'));
    const li = document.createElement('li');
    li.append(a);
    return li;
  }

  function look() {
    const found = finder.find(field.value);
    const blank = finder.blank(field.value);
    list.hidden = !blank;
    hits.hidden = blank;
    const out = document.createElement(found.length ? 'ul' : 'p');
    out.append(...(found.length ? found.map(item) : [finder.none(field.value)]));
    hits.replaceChildren(out);
    hits.scrollTop = 0;
  }

  function clear() {
    field.value = '';
    look();
  }

  function search() {
    if (!isOpen()) openIt();
    field.focus();
    field.select();
  }

  function step(d) {
    const stops = [field, ...hits.querySelectorAll('a')];
    stops[stops.indexOf(document.activeElement) + d]?.focus();
  }

  function openIt() {
    aside.classList.add('open');
    panel.inert = false;
    button.setAttribute('aria-expanded', 'true');
    (panel.querySelector('[aria-current]') ?? panel).focus();
  }

  function close(entry) {
    clear();
    aside.classList.remove('open');
    panel.inert = true;
    button.setAttribute('aria-expanded', 'false');
    if (entry) document.activeElement.blur();
    else button.focus();
  }

  aside.removeAttribute('hidden');
  panel.inert = true;
  mark();
  document.addEventListener('opened', mark);
  button.addEventListener('click', () => (isOpen() ? close() : openIt()));
  glass.addEventListener('click', search);
  field.addEventListener('input', look);
  field.form.addEventListener('submit', e => {
    e.preventDefault();
    hits.querySelector('a')?.click();
  });
  panel.addEventListener('keydown', e => {
    if (e.key === 'Escape' && field.value) {
      e.preventDefault();
      e.stopPropagation();
      clear();
      field.focus();
    } else if (!hits.hidden && ['ArrowDown', 'ArrowUp'].includes(e.key)) {
      e.preventDefault();
      step(e.key === 'ArrowDown' ? 1 : -1);
    }
  });
  document.addEventListener('keydown', e => {
    if (e.key !== '/' || e.metaKey || e.ctrlKey || e.altKey) return;
    if (document.documentElement.dataset.theme === 'matrix' || e.target.closest?.('input, textarea, select, [contenteditable]')) return;
    e.preventDefault();
    e.stopPropagation();
    search();
  }, true);
  scrim.addEventListener('click', () => close());
  document.addEventListener('click', e => {
    if (e.defaultPrevented && isOpen()) close(true);
  });
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape' && isOpen()) close();
  });
  aside.addEventListener('keydown', e => {
    if (e.key !== 'Escape' && (isOpen() || e.key === ' ' || e.key === 'Enter')) e.stopPropagation();
  });
})();
} catch (e) {
  console.error(e);
}
const rain = (() => {
  const GLYPHS = 'ｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾅﾆﾇﾈﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾗﾘﾜ0123456789:=*+<>$#';
  const glyph = () => GLYPHS[Math.floor(Math.random() * GLYPHS.length)];
  const SHARP = 120;
  const calm = matchMedia('(prefers-reduced-motion: reduce)');

  return (host, picture) => {
    const canvas = document.createElement('canvas');
    const pen = canvas.getContext('2d');
    if (!pen) return;
    canvas.setAttribute('aria-hidden', 'true');
    host.prepend(canvas);
    let W = 8, H = 12, cols, rows, weight, lit, heads, rings, frame, last = 0, seen = true, drawn = 0;

    function sample() {
      const box = host.getBoundingClientRect();
      const at = picture.getBoundingClientRect();
      const small = document.createElement('canvas');
      small.width = cols * 4;
      small.height = rows * 4;
      const ink = small.getContext('2d', { willReadFrequently: true });
      weight = new Float32Array(cols * rows);
      let data;
      try {
        ink.drawImage(picture, (at.left - box.left) / W * 4, (at.top - box.top) / H * 4, at.width / W * 4, at.height / H * 4);
        data = ink.getImageData(0, 0, small.width, small.height).data;
      } catch {
        return;
      }
      for (let y = 0; y < small.height; y++) {
        for (let x = 0; x < small.width; x++) {
          const i = (y * small.width + x) * 4;
          weight[(y >> 2) * cols + (x >> 2)] += data[i + 1] / 255 * data[i + 3] / 255 / 16;
        }
      }
    }

    function size() {
      const box = host.getBoundingClientRect();
      if (!box.width || !box.height) return;
      [W, H] = box.width < 600 ? [6, 9] : [8, 12];
      const scale = Math.min(devicePixelRatio || 1, 2);
      canvas.width = box.width * scale;
      canvas.height = box.height * scale;
      pen.setTransform(scale, 0, 0, scale, 0, 0);
      pen.font = `${H - 1}px ui-monospace, Menlo, Consolas, monospace`;
      pen.textBaseline = 'top';
      cols = Math.ceil(box.width / W);
      rows = Math.ceil(box.height / H);
      sample();
      const fresh = new Uint8Array(cols * rows);
      if (lit?.length === fresh.length) fresh.set(lit);
      else if (drawn > 90 || calm.matches) fresh.fill(1);
      lit = fresh;
      heads = Array.from({ length: cols }, () => ({ y: -Math.random() * rows, v: 0.35 + Math.random() * 0.75 }));
      rings = [];
      if (calm.matches) picture.classList.add('sharp');
    }

    function put(x, y, color) {
      pen.fillStyle = color;
      pen.fillText(glyph(), x * W, y * H);
    }

    function shine(share) {
      for (let i = 0; i < weight.length; i++) {
        const w = weight[i];
        if (w < 0.045 || !lit[i] || Math.random() > share) continue;
        const power = Math.min(1, 0.22 + w * 2.6);
        put(i % cols, Math.floor(i / cols), `rgba(${Math.round(90 * power)}, 255, ${Math.round(130 * power)}, ${power})`);
      }
    }

    function fall() {
      heads.forEach((head, x) => {
        const before = Math.floor(head.y);
        head.y += head.v;
        const now = Math.floor(head.y);
        for (let y = Math.max(0, before); y < now && y < rows; y++) {
          const i = y * cols + x;
          const hit = weight[i] > 0.045;
          lit[i] = 1;
          if (hit && drawn > SHARP) continue;
          put(x, y, hit ? '#f1fff4' : 'rgba(57, 255, 106, 0.42)');
        }
        if (head.y > rows && Math.random() > 0.985) {
          head.y = -Math.random() * 12;
          head.v = 0.3 + Math.random() * 0.7;
        }
      });
    }

    function spread() {
      rings = rings.filter(ring => (ring.r += 1.6) < 46);
      rings.forEach(ring => {
        for (let a = 0; a < 6.283; a += 0.7 / ring.r) {
          const x = Math.round(ring.x + Math.cos(a) * ring.r);
          const y = Math.round(ring.y + Math.sin(a) * ring.r * W / H);
          if (x < 0 || y < 0 || x >= cols || y >= rows) continue;
          put(x, y, weight[y * cols + x] > 0.045 ? '#ffffff' : `rgba(125, 255, 160, ${0.7 - ring.r / 70})`);
        }
      });
    }

    function tick(time) {
      frame = null;
      if (!canvas.isConnected) return watch.disconnect();
      if (!seen || document.hidden) return;
      frame = requestAnimationFrame(tick);
      if (time - last < 40 || !weight) return;
      last = time;
      drawn += 1;
      pen.fillStyle = 'rgba(3, 6, 4, 0.13)';
      pen.fillRect(0, 0, cols * W, rows * H);
      fall();
      if (drawn === 100) lit.fill(1);
      if (drawn === SHARP) picture.classList.add('sharp');
      shine(Math.max(0.004, 0.16 * Math.min(1, 1 - (drawn - SHARP) / 40)));
      spread();
    }

    const wake = () => {
      if (!frame && !calm.matches) frame = requestAnimationFrame(tick);
    };
    const drop = e => {
      const box = canvas.getBoundingClientRect();
      rings?.push({ x: (e.clientX - box.left) / W, y: (e.clientY - box.top) / H, r: e.type === 'click' ? 1 : 40 });
    };
    const watch = new IntersectionObserver(([entry]) => {
      seen = entry.isIntersecting;
      if (seen) wake();
    });
    new ResizeObserver(size).observe(host);
    watch.observe(host);
    host.addEventListener('click', drop);
    document.addEventListener('visibilitychange', wake);
    const begin = () => {
      size();
      wake();
    };
    if (picture.complete) begin();
    else picture.addEventListener('load', begin, { once: true });
  };
})();
const tapeWords = text => text.trim().split(/\s+/).join(' ');

function tapeRun(tapes) {
  return Object.keys(tapes).sort((a, b) => a - b).flatMap(mark => tapes[mark].map(take => ({ ...take, mark })));
}

function tapeStart(run) {
  return Math.max(0, run.findIndex(take => take.mark === '6'));
}

function tapeStep(run, place, typed) {
  const want = tapeWords(typed);
  const ls = want === 'dude ls';
  const hits = run.flatMap((take, i) => (tapeWords(take.command) === want ? [i] : []));
  const i = hits.find(n => (ls ? n >= place : n > place)) ?? hits.findLast(n => n <= place);
  if (i === undefined) return null;
  return { take: run[i], place: ls ? place : i };
}

const TAPE_PAGE = [3, 6, 4];
const TAPE_TEXT = [169, 216, 181];
const TAPE_NAMED = [
  0x000000, 0xf2544b, 0x3fc45f, 0xd9a520,
  0x5f9bff, 0xd670d6, 0x2cc3c3, 0xd0d0d0,
  0x8a8a8a, 0xff8078, 0x7dffa0, 0xffe066,
  0x8fbcff, 0xf0a0f0, 0x7fe9e9, 0xffffff
];

const tapeHex = hex => [hex >> 16, (hex >> 8) & 255, hex & 255];

function tapeCube(n) {
  const steps = [Math.floor(n / 36), Math.floor(n / 6) % 6, n % 6];
  return steps.map(step => (step ? step * 40 + 55 : 0));
}

function tapeIndexed(n) {
  if (!(n <= 255)) return null;
  if (n < 16) return tapeHex(TAPE_NAMED[n]);
  return n < 232 ? tapeCube(n - 16) : Array(3).fill(n * 10 - 2312);
}

function tapeTrue(rgb) {
  return rgb.length === 3 && rgb.every(part => part <= 255) ? rgb : null;
}

function tapeLong(codes) {
  const [kind, ...rest] = codes.splice(0, codes[0] === 5 ? 2 : 4);
  if (kind === 5) return tapeIndexed(rest[0]);
  return kind === 2 ? tapeTrue(rest) : null;
}

function tapeShort(code) {
  const base = [30, 40, 90, 100].find(at => code >= at && code < at + 8);
  if (!base) return {};
  const color = tapeHex(TAPE_NAMED[code - base + (base < 90 ? 0 : 8)]);
  return base % 60 === 30 ? { fg: color } : { bg: color };
}

const TAPE_CODES = {
  9: () => ({ gone: true }),
  29: () => ({ gone: false }),
  38: codes => ({ fg: tapeLong(codes) }),
  39: () => ({ fg: null }),
  48: codes => ({ bg: tapeLong(codes) }),
  49: () => ({ bg: null })
};

function tapeCode(mode, codes) {
  const code = codes.shift();
  if (code === 0) return {};
  return { ...mode, ...(TAPE_CODES[code]?.(codes) ?? tapeShort(code)) };
}

function tapeSgr(mode, params) {
  const codes = params.split(';').map(Number);
  let next = mode;
  while (codes.length) next = tapeCode(next, codes);
  return next;
}

function tapeLinear(part) {
  const v = part / 255;
  return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
}

function tapeLight(rgb) {
  const [r, g, b] = rgb.map(tapeLinear);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

function tapeContrast(one, two) {
  const [low, high] = [one, two].map(tapeLight).sort((a, b) => a - b);
  return (high + 0.05) / (low + 0.05);
}

function tapeRead(text, back) {
  if (tapeContrast(text, back) >= 4.5) return text;
  const [black, white] = [[0, 0, 0], [255, 255, 255]];
  const dark = tapeContrast(black, back) > tapeContrast(white, back);
  return dark ? black : white;
}

const tapeRgb = rgb => `rgb(${rgb.join(', ')})`;

function tapeStyle({ fg, bg }) {
  if (!fg && !bg) return {};
  const color = tapeRgb(tapeRead(fg ?? TAPE_TEXT, bg ?? TAPE_PAGE));
  return bg ? { color, backgroundColor: tapeRgb(bg) } : { color };
}
const LIVE_END = /\x1b\]777;exit=(\d+)\x07$/;
const LIVE_HOLD = /^\x1b\]777;exit=\d*\x07?$/;

const isLive = text => /^dude(\s|$)/.test(text.trim());

const isStop = e => e.key === 'c' && e.ctrlKey && !e.metaKey && !e.shiftKey && !e.altKey;

const liveCols = (px, ch) => Math.min(500, Math.max(1, Math.floor(px / ch)));

function liveCut(raw) {
  const at = raw.lastIndexOf('\x1b');
  const tail = raw.slice(at);
  const held = at >= 0 && ('\x1b]777;exit='.startsWith(tail) || LIVE_HOLD.test(tail));
  return held ? { text: raw.slice(0, at), rest: tail } : { text: raw, rest: '' };
}

function liveEnd(raw) {
  const end = raw.match(LIVE_END);
  return end ? { text: raw.slice(0, end.index), exit: Number(end[1]) } : { text: raw, exit: null };
}

async function liveRun(send, line, cols, put, open, code) {
  let res;
  try {
    res = await send('/run', new URLSearchParams({ line, rows: 24, cols, ...(code && { code }) }));
  } catch (e) {
    return 'lost';
  }
  if (res.status === 422) {
    const refused = (await res.text()).trim();
    return refused ? { refused } : 'lost';
  }
  if (res.status === 409) return 'busy';
  if (res.status === 410) return 'late';
  if (res.status === 428) return res.json();
  if (res.status !== 200) return 'lost';
  if (res.headers.get('Run')) return open(res);
  const reader = res.body.getReader();
  const utf8 = new TextDecoder();
  let held = '';
  for (let part = await reader.read(); !part.done; part = await reader.read()) {
    held += utf8.decode(part.value, { stream: true });
    const cut = liveCut(held);
    put(cut.text);
    held = cut.rest;
  }
  const end = liveEnd(held + utf8.decode());
  put(end.text);
  return end.exit === null ? 'stopped' : 'done';
}

const TAPE_NOTE = 'This is a tape. For the real one: dude guide';
const LIVE_TAPE_NOTE = 'This is a tape. For the real one, use your own terminal.';

const LIVE_NONE = 'This one changes something or starts Claude. ' +
  'Type it in your own terminal for now.';

const tapeNone = (live, text, words) => (live && isLive(text) ? LIVE_NONE : words);

const tapeNote = (live, noted) => (live ? LIVE_TAPE_NOTE : noted ? '' : TAPE_NOTE);

const PUT_FRONT = /(<span class="front dude">dude:~\$<\/span>) (dude [^\n<]*)/g;
const PUT_CODE = /(?<!<pre[^>]*>)<code>(dude [^\n<]*)<\/code>/g;
const putSpan = cmd => `<span class="put" role="button" tabindex="0" data-put="${cmd.replace(/"/g, '&quot;')}">${cmd}</span>`;
const livePut = html => html.replace(PUT_FRONT, (all, front, cmd) => `${front} ${putSpan(cmd)}`).replace(PUT_CODE, (all, cmd) => `<code>${putSpan(cmd)}</code>`);
const putFill = (put, collapsed) => (collapsed && put ? put.trim() : '');
const TERM_NAMES = [
  'black', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'white',
  'brightBlack', 'brightRed', 'brightGreen', 'brightYellow',
  'brightBlue', 'brightMagenta', 'brightCyan', 'brightWhite'
];

const termHex = rgb =>
  `#${rgb.map(part => part.toString(16).padStart(2, '0')).join('')}`;

const termNamed = () => Object.fromEntries(
  TERM_NAMES.map((name, n) => [name, termHex(tapeHex(TAPE_NAMED[n]))]));

const termTheme = () => ({
  ...termNamed(),
  background: termHex(TAPE_PAGE), foreground: termHex(TAPE_TEXT),
  cursor: '#39ff6a', cursorAccent: termHex(TAPE_PAGE),
  selectionBackground: '#1f5a30'
});

const termLook = () => ({
  theme: termTheme(),
  drawBoldTextInBrightColors: false,
  minimumContrastRatio: 4.5
});

let termKit = null;

const termTag = (tag, props) => new Promise((onload, onerror) => {
  const el = document.createElement(tag);
  document.head.append(Object.assign(el, props, { onload, onerror }));
});

async function termFetch() {
  const css = { rel: 'stylesheet', href: '/term/xterm.css' };
  const scripts = ['/term/xterm.js', '/term/fit.js'];
  const tags = scripts.map(src => termTag('script', { src }));
  await Promise.all([termTag('link', css), ...tags]);
  return { Terminal: globalThis.Terminal, Fit: globalThis.FitAddon.FitAddon };
}

const termLoad = () => (termKit ??= termFetch().catch(e => {
  termKit = null;
  throw e;
}));

const termPost = (send, run) => (path, body) =>
  send(path, new URLSearchParams({ run, ...body }))
    .then(res => res.status, () => 0);

const termFirst = text => text.match(/^.{1,5000}/su)[0];

function termKeys(post, lost) {
  let held = '';
  let busy = false;
  let over = false;
  const stop = () => (over = true);
  const give = async () => {
    const keys = termFirst(held);
    held = held.slice(keys.length);
    const status = await post('/keys', { keys });
    if (over || status === 204) return;
    stop();
    if (status !== 410) lost();
  };
  const drain = async () => {
    busy = true;
    while (held && !over) await give();
    busy = false;
  };
  const add = text => {
    held += text;
    if (!busy) drain();
  };
  return { add, stop };
}

function termSize(post, term, fit) {
  let last = '';
  let line = Promise.resolve();
  return () => {
    fit.fit();
    const { rows, cols } = term;
    if (last === `${rows} ${cols}`) return;
    last = `${rows} ${cols}`;
    line = line.then(() => post('/size', { rows, cols }));
  };
}

function termQuiet(act) {
  let timer = null;
  const stop = () => clearTimeout(timer);
  const later = () => {
    stop();
    timer = setTimeout(act, 100);
  };
  return { later, stop };
}

function termJoin(one, two) {
  const all = new Uint8Array(one.length + two.length);
  all.set(one);
  all.set(two, one.length);
  return all;
}

function termCut(bytes) {
  const at = bytes.lastIndexOf(27);
  const tail = String.fromCharCode(...bytes.slice(at).slice(0, 32));
  const end = at >= 0 && liveCut(tail).rest ? at : bytes.length;
  return { out: bytes.slice(0, end), rest: bytes.slice(end) };
}

async function termPour(reader, write) {
  let rest = new Uint8Array();
  for (let part = await reader.read(); !part.done; part = await reader.read()) {
    const cut = termCut(termJoin(rest, part.value));
    if (cut.out.length) write(cut.out);
    rest = cut.rest;
  }
  return liveEnd(String.fromCharCode(...rest));
}

const termFlush = term => new Promise(done => term.write(new Uint8Array(), done));

function termText(term) {
  const { normal } = term.buffer;
  const rows = Array.from({ length: normal.length }, (_, row) => normal.getLine(row).translateToString(true));
  while (rows.at(-1) === '') rows.pop();
  return rows.join('\n');
}

function termOpen(kit, stage) {
  const term = new kit.Terminal({ ...stage.font, ...termLook() });
  const fit = new kit.Fit();
  term.loadAddon(fit);
  term.attachCustomKeyEventHandler(e => !e.metaKey);
  term.open(stage.box);
  return { term, size: fit };
}

function termWire(post, { term, size }, lost) {
  const keys = termKeys(post, lost);
  const fit = termSize(post, term, size);
  const quiet = termQuiet(fit);
  term.onData(keys.add);
  addEventListener('resize', quiet.later);
  fit();
  const close = () => {
    removeEventListener('resize', quiet.later);
    quiet.stop();
    keys.stop();
    term.dispose();
  };
  return { keys, fit, close };
}

function termStart(post, view, stage, lost) {
  const wire = termWire(post, view, lost);
  stage.focus = () => {
    wire.fit();
    view.term.focus();
  };
  wire.keys.add(stage.early());
  stage.focus();
  return wire;
}

async function termRun(send, res, stage) {
  const reader = res.body.getReader();
  const post = termPost(send, res.headers.get('Run'));
  const lost = () => reader.cancel().catch(() => {});
  let wire = null;
  try {
    const view = termOpen(await termLoad(), stage);
    wire = termStart(post, view, stage, lost);
    const { exit } = await termPour(reader, bytes => view.term.write(bytes));
    if (exit === null) return 'stopped';
    await termFlush(view.term);
    return { exit, keyed: stage.keyed(), text: termText(view.term) };
  } catch (e) {
    return 'stopped';
  } finally {
    wire?.close();
    stage.lift();
    lost();
  }
}

const termMute = box => ['keydown', 'keyup', 'click'].forEach(type =>
  box.addEventListener(type, e => e.stopPropagation()));

const TERM_BYTES = {
  Escape: '\x1b', Tab: '\t', Enter: '\r', Backspace: '\x7f',
  ArrowUp: '\x1b[A', ArrowDown: '\x1b[B',
  ArrowRight: '\x1b[C', ArrowLeft: '\x1b[D'
};

function termByte({ key, ctrlKey, metaKey, altKey, isComposing }) {
  if (metaKey || altKey || isComposing) return undefined;
  if (ctrlKey) return key.toLowerCase() === 'c' ? '\x03' : undefined;
  return TERM_BYTES[key];
}

function termTyped(wait, typed) {
  return (byte = '') => {
    typed += wait.value + byte;
    wait.value = '';
    return typed;
  };
}

function termEarly(wait, before = '') {
  const typed = termTyped(wait, before);
  const take = e => {
    const byte = termByte(e);
    if (byte) e.preventDefault();
    if (byte) typed(byte);
  };
  return { typed, take };
}

const termPlain = text => text.replace(/\r\n?/g, '\n');

function termLine(text) {
  const kept = [];
  const plain = text.replace(/\x1b(\[[A-D])?|\t/g, '').replace(/\n/g, ' ');
  for (const it of plain) it === '\x7f' ? kept.pop() : kept.push(it);
  return kept.join('');
}

function termBox(panes) {
  const wait = document.createElement('textarea');
  const box = Object.assign(document.createElement('div'), { id: 'term' });
  wait.setAttribute('aria-label', 'Terminal');
  box.append(wait);
  termMute(box);
  panes.append(box);
  return { box, wait };
}

const MODIFIERS = ['Shift', 'Control', 'Alt', 'Meta', 'CapsLock'];

function termStage(shell, panes, under, font, before) {
  const { box, wait } = termBox(panes);
  const hold = e => box.contains(e.target) || e.preventDefault();
  const cover = inert => under.forEach(el => Object.assign(el, { inert }));
  const { typed, take } = termEarly(wait, before);
  let keyed = before !== '';
  const reader = e => {
    if (!e.metaKey && !MODIFIERS.includes(e.key)) keyed = true;
  };
  box.addEventListener('keydown', reader, true);
  box.addEventListener('paste', reader, true);
  const early = () => {
    wait.remove();
    return typed().replace(/\n/g, '\r');
  };
  const lift = () => {
    shell.removeEventListener('mousedown', hold);
    cover(false);
    box.remove();
  };
  wait.addEventListener('keydown', take);
  shell.addEventListener('mousedown', hold);
  cover(true);
  wait.focus();
  return { box, font, early, lift, keyed: () => keyed, focus: () => wait.focus() };
}
try {
(() => {
  const safe = (read, or) => { try { return read(); } catch (e) { return or; } };
  const root = document.documentElement;
  const screen = document.getElementById('screen');
  const log = document.getElementById('log');
  const form = document.getElementById('prompt');
  const input = document.getElementById('command');
  const label = form.querySelector('label');
  const tree = document.getElementById('tree');
  const at = document.getElementById('at');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  const touch = matchMedia('(pointer: coarse)');
  const on = () => root.dataset.theme === 'matrix';
  const slug = id => id.replace(/_\d+$/, '');

  const texts = new Map();
  safe(() => [...document.querySelectorAll('#book > .page[id] > .text')], []).forEach(text => {
    const id = slug(text.parentElement.id);
    texts.set(id, [...(texts.get(id) ?? []), text]);
  });

  let dir = '';
  const rows = safe(() => [...document.querySelectorAll('#book .contents li')], []);
  const unit = li => {
    const id = li.dataset.id ?? li.querySelector('a').hash.slice(1);
    const kind = li.classList.contains('part') ? 'part' : 'pattern';
    if (kind === 'part') dir = id;
    return { id, kind, dir: kind === 'part' ? '' : dir, texts: texts.get(id) ?? [] };
  };
  const units = rows.filter(li => li.dataset.id || li.querySelector('a')).flatMap(li => safe(() => [unit(li)], [])).concat(['glossary', 'index'].map(id => ({ id, kind: id, dir: '', texts: texts.get(id) ?? [] })));

  const parts = units.filter(u => u.kind === 'part');
  const inside = folder => units.filter(u => u.dir === folder && u.kind === 'pattern');
  const files = units.filter(u => u.kind !== 'part' && u.texts.length);
  const path = u => (u.dir ? u.dir + '/' : '') + u.id + (u.kind === 'part' ? '/' : '.md');
  const names = ['help', 'ls', 'cat', 'cd', 'next', 'prev', 'grep', 'man', 'home', 'split', 'clear', 'exit'];
  const terms = new Map(safe(() => [...document.querySelectorAll('#book dt[id]')], []).map(dt => [dt.id, dt]));

  let cwd = '';
  let here = null;
  let past = [];
  let back = 0;
  let noted = false;
  let asked = null;

  const node = (tag, props = {}, ...kids) => {
    const el = Object.assign(document.createElement(tag), props);
    el.append(...kids);
    return el;
  };
  const ps = () => `dude:~${cwd ? '/' + cwd : ''}$`;
  const link = (run, text, kind = '') => {
    const a = node('a', { href: '#', className: kind }, text);
    a.dataset.run = run;
    return a;
  };
  const line = (...kids) => node('p', {}, ...kids);

  function find(word) {
    const id = word.replace(/^[~.]?\/+/, '').replace(/\/$/, '').split('/').pop().replace(/\.md$/, '').replace(/[ -]/g, '_').toLowerCase();
    return units.find(u => u.id === id);
  }

  function runFor(id) {
    if (terms.has(id)) return `man ${id.slice(5)}`;
    const unit = units.find(u => u.id === id) ?? units.find(u => u.id === slug(id));
    if (unit) return unit.kind === 'part' ? `ls ${unit.id}` : `cat ${path(unit)}`;
    if (id === 'back') return 'cat index.md';
    return slug(id) === 'contents' ? 'ls' : 'home';
  }

  function clean(el) {
    const copy = el.cloneNode(true);
    copy.removeAttribute('id');
    copy.querySelectorAll('[id]').forEach(x => x.removeAttribute('id'));
    copy.querySelectorAll('.number').forEach(x => x.remove());
    if (reel) copy.innerHTML = livePut(copy.innerHTML);
    copy.querySelectorAll('a[href^="#"]').forEach(a => (a.dataset.run = runFor(a.hash.slice(1))));
    return copy;
  }

  const file = u => u.id + (u.kind === 'part' ? '/' : '.md');
  const item = u => {
    if (u.kind === 'part') return link(`ls ${u.id}`, file(u), 'dir');
    return u.texts.length ? link(`cat ${path(u)}`, file(u), 'file') : node('span', { className: 'dim' }, file(u));
  };
  const listing = list => node('div', { className: 'ls' }, ...list.map(item));

  function cat(unit) {
    const body = unit.texts.flatMap(t => {
      const kids = [...t.children].map(clean);
      if (kids[0]) kids[0].dataset.at = t.parentElement.id;
      return kids;
    });
    if (body[0]?.tagName !== 'H1') body.unshift(node('h1', {}, unit.id[0].toUpperCase() + unit.id.slice(1).replace(/_/g, ' ')));
    const out = node('article', {}, ...body);
    const i = files.indexOf(unit);
    const next = reach(i + 1);
    if (next) out.append(node('p', { className: 'more' }, '-- EOF -- ', link('next', `next: ${path(next)}`)));
    return out;
  }

  function motd() {
    const out = document.getElementById('motd').content.cloneNode(true);
    const count = { chapters: files.filter(u => u.dir).length, terms: terms.size };
    Object.entries(count).forEach(([key, n]) => (out.querySelector(`[data-fact="${key}"]`).textContent = n));
    out.querySelector('.facts').append(line('Tap a name or type a command. ', link('help', 'help'), ' lists them.'), listing(parts));
    return out;
  }

  const RUG = Array.from({ length: 13 }, (_, y) => Array.from({ length: 21 }, (_, x) => {
    const edge = Math.min(x, 20 - x, y, 12 - y);
    return (edge < 3 ? '█░▓'[edge] : '█▓▒░ ░▒▓'[(Math.abs(x - 10) + Math.abs(y - 6)) % 8]).repeat(2);
  }).join(''));
  const LANE = 26;
  const PINS = ['▲ ▲ ▲ ▲', ' ▲ ▲ ▲ ', '  ▲ ▲  ', '   ▲   '];

  function bowl() {
    const out = node('pre', { className: 'lane' });
    const lane = (ball, down) => PINS.map((row, i) =>
      (i === 3 && ball < LANE ? '─'.repeat(ball) + '●' + '─'.repeat(LANE - ball - 1) : (i === 3 ? '─' : ' ').repeat(LANE)) + '  ' + (down ? row.replace(/▲/g, () => '×⟋⟍·'[Math.floor(Math.random() * 4)]) : row)).join('\n');
    const end = () => (out.textContent = lane(LANE, true) + '\n\nSTRIKE. The dude abides.');
    if (calm.matches) end();
    else {
      let ball = 0;
      const roll = setInterval(() => {
        if (!out.isConnected && ball > 1) return clearInterval(roll);
        if (ball < LANE) return (out.textContent = lane(ball++, false));
        clearInterval(roll);
        end();
      }, 45);
    }
    out.textContent = lane(0, false);
    return out;
  }

  const FORTUNES = ['Yeah, well, that is just, like, your opinion, man.', 'Sometimes you eat the bar, and sometimes the bar eats you.', 'A dude that asks is a dude that does not abide.', 'Strikes and gutters, ups and downs.', 'There is no spoon. There is a white russian.'];
  const quote = text => () => line(text);
  const EGGS = {
    abide: quote('The dude abides.'),
    whoami: quote('the human'),
    bowl,
    rug: () => node('div', {}, node('pre', { className: 'rug' }, RUG.join('\n')), line('It really ties the shell together.')),
    fortune: () => line(FORTUNES[Math.floor(Math.random() * FORTUNES.length)]),
    rm: quote('rm: not allowed here. Use mv to /tmp, man.'),
    sudo: quote('Careful, man, there is a beverage here.'),
    vim: quote('You are out of your element. This shell is read-only.'),
    emacs: quote('This aggression will not stand, man.'),
    red: () => line('You stay in the shell. ', link('ls part_1', 'ls part_1')),
    pwd: () => line('/home/dude' + (cwd ? '/' + cwd : '')),
    date: () => line(new Date().toString()),
    uptime: quote('up since 1998, load average: 0.00, 0.00, 0.00'),
  };

  function grep(word) {
    if (!word) return line('usage: grep word');
    const low = word.toLowerCase();
    const hits = files.filter(u => u.kind !== 'index').flatMap(u => u.texts
      .flatMap(t => [...t.querySelectorAll('p, li, dt, pre')])
      .flatMap(el => el.textContent.split('\n'))
      .filter(text => text.toLowerCase().includes(low))
      .map(text => [u, text.trim()]));
    if (!hits.length) return line(`grep: ${word}: no match`);
    return node('div', { className: 'grep' }, ...hits.slice(0, 60).map(([u, text]) => {
      const i = text.toLowerCase().indexOf(low);
      return line(link(`cat ${path(u)}`, path(u)), ': ', text.slice(0, i), node('mark', {}, text.slice(i, i + word.length)), text.slice(i + word.length));
    }), line(`${hits.length} lines`));
  }

  function man(word) {
    const dt = terms.get('term_' + word.toLowerCase().replace(/[ -]/g, '_'));
    if (!dt) return null;
    return node('article', {}, node('h1', {}, dt.textContent), ...[...dt.nextElementSibling.children].map(clean));
  }

  const reach = i => (reel && ['glossary', 'index'].includes(files[i]?.kind) ? undefined : files[i]);

  function step(d) {
    const i = files.indexOf(here);
    return reach(i < 0 ? (d > 0 ? 0 : -1) : i + d);
  }

  const help = () => node('dl', { className: 'help' }, ...[
    ['ls', 'list the files'], ['ls part_1', 'list one folder'], ...(files[0] ? [[`cat ${files[0].id}`, 'read a file']] : []),
    ['next', 'read the next file'], ['prev', 'read the file before'], ['grep dude', 'find a word'], ['/dude', 'search in the file pane'],
    ['man riley', 'explain a term'], ['split', 'open or close the file pane'], ['home', 'go to the start'], ['clear', 'clean the screen'], ['exit', 'take the blue pill'], ['bowl', 'mark it zero'],
  ].flatMap(([run, text]) => [node('dt', {}, link(run, run)), node('dd', {}, text)]));

  const tape = document.getElementById('tapes');
  const reel = tape ? safe(() => tapeRun(JSON.parse(tape.textContent)), null) : null;
  const meta = document.querySelector('meta[name="dude-live"]');
  const live = meta !== null;
  const said = document.querySelector('meta[name="dude-line"]')?.content ?? '';
  let lineSaid = false;
  let spot = reel ? tapeStart(reel) : 0;
  const SCREEN = /^(dude yolo|claude( agents)?)( |$)/;
  const SAY = {
    screen: "That one opens a whole screen, and I haven't got it on tape. Type it in your own terminal, man.",
    none: "I haven't got that one on tape. Type it in your own terminal, man.",
  };
  const say = text => node('p', { className: 'say' }, text);
  function tell() {
    if (lineSaid || !said) return;
    lineSaid = true;
    log.append(line(said));
  }
  const pause = ms => new Promise(ok => setTimeout(ok, Math.min(ms, 300)));

  function tinted(mode, text) {
    const el = node('span', { className: mode.gone ? 'gone' : '' }, text);
    Object.assign(el.style, tapeStyle(mode));
    return el;
  }

  function paint(raw) {
    const parts = raw.replace(/\r/g, '').split(/\x1b\[([\d;?]*)[ -\/]*([@-~])/);
    const out = [];
    let mode = {};
    for (let i = 0; i < parts.length; i += 3) {
      const text = parts[i].replace(/\x1b/g, '');
      if (text) out.push(tinted(mode, text));
      if (parts[i + 2] === 'm') mode = tapeSgr(mode, parts[i + 1]);
    }
    return out;
  }

  const follow = out => log.lastElementChild?.contains(out) && form.scrollIntoView({ block: 'nearest' });

  function show(pieces) {
    const out = node('pre', { className: 'tape' });
    let raw = '';
    (async () => {
      for (const [ms, text] of pieces) {
        await pause(ms);
        raw += text;
        out.replaceChildren(...paint(raw));
        narrow(out);
        follow(out);
      }
    })();
    return out;
  }

  function play(text) {
    const typed = tapeWords(text);
    if (SCREEN.test(typed)) return [say(SAY.screen)];
    const step = reel && tapeStep(reel, spot, typed);
    if (!step) return [say(tapeNone(live, typed, SAY.none))];
    spot = step.place;
    const note = tapeNote(live, noted);
    noted = true;
    const parts = [note && say(note), step.take.pieces.length && show(step.take.pieces)];
    return [node('div', {}, ...parts.filter(Boolean))];
  }

  function answer(text) {
    const [name, ...rest] = text.split(/\s+/);
    const word = rest.join(' ');
    const unit = find(word || name);
    if (Object.hasOwn(EGGS, name)) return [EGGS[name](word)];
    if (reel && ['dude', 'claude'].includes(name)) return play(text);
    if (name === 'home') { here = null; cwd = ''; return [motd(), 'cover']; }
    if (name === 'help') return [help()];
    if (name === 'cd') {
      if (word && !['~', '/', '..'].includes(word) && unit?.kind !== 'part') return [line(`cd: no such directory: ${word}`)];
      cwd = unit?.kind === 'part' ? unit.id : '';
      return [''];
    }
    if (name === 'ls') {
      const root = ['~', '/', '..'].includes(word);
      if (word && !root && !unit) return [line(`ls: ${word}: No such file or directory`)];
      if (unit && unit.kind !== 'part') return [listing([unit])];
      const folder = word ? (root ? '' : unit.id) : cwd;
      return [listing(folder ? inside(folder) : parts), folder || 'contents'];
    }
    if (name === 'grep') return [grep(word)];
    if (name === 'man') {
      const page = man(word);
      return page ? [page, 'term_' + word.toLowerCase().replace(/[ -]/g, '_')] : [line(`No manual entry for ${word || 'nothing'}`)];
    }
    const target = name === 'next' ? step(1) : name === 'prev' ? step(-1) : unit;
    if (['next', 'prev'].includes(name) && !target) return [reel && name === 'next' ? line("That was Part 1, man. It's your line.") : line(`${name}: no more files`)];
    if (name === 'cat' && !word) return [line('usage: cat file')];
    if (name === 'cat' && !target) return [line(`cat: ${word}: No such file or directory`)];
    if (name !== 'cat' && !['next', 'prev'].includes(name) && (word || !target)) return [line(`dude: command not found: ${name}`)];
    if (target.kind === 'part') return name === 'cat' ? [line(`cat: ${word}: Is a directory`)] : answer(`ls ${target.id}`);
    if (!target.texts.length) return [line(`cat: ${path(target)}: no page yet`)];
    here = target;
    return [cat(target), target.id];
  }

  const twigs = list => list.map((u, i) => [i === list.length - 1 ? '└── ' : '├── ', u, i === list.length - 1 ? '    ' : '│   ']);

  function plant() {
    const row = (stem, u) => {
      const a = item(u);
      a.dataset.id = u.id;
      return node('li', {}, node('span', { ariaHidden: 'true' }, stem), a);
    };
    const top = twigs(parts);
    tree.replaceChildren(node('p', {}, link('home', '~', 'dir')), node('ul', {}, ...top.flatMap(([stem, u, pad]) =>
      [row(stem, u), ...twigs(inside(u.id)).map(([twig, f]) => row(pad + twig, f))])));
  }

  function split(open) {
    tree.hidden = !open;
    document.querySelector('[data-run="split"]')?.setAttribute('aria-pressed', String(open));
    try {
      localStorage.setItem('book_split', open ? 'on' : 'off');
    } catch (e) {}
    draw();
  }

  function draw() {
    label.textContent = asked ? asked.question : ps();
    at.textContent = here ? `0:${here.id}*` : '0:~*';
    tree.querySelectorAll('[aria-current]').forEach(a => a.removeAttribute('aria-current'));
    const row = here && tree.querySelector(`[data-id="${here.id}"]`);
    row?.setAttribute('aria-current', 'page');
    if (row && !tree.hidden) tree.scrollTop += row.getBoundingClientRect().top - tree.getBoundingClientRect().top - tree.clientHeight / 2;
  }

  const NOISE = 'ｱｶｻﾀﾅﾊﾏﾔﾗﾜ0123456789:=*+<>$#';

  function decode(out) {
    const low = screen.getBoundingClientRect().bottom;
    const walk = document.createTreeWalker(out, NodeFilter.SHOW_TEXT);
    const cells = [];
    while (walk.nextNode()) {
      const text = walk.currentNode;
      const top = text.parentElement.getBoundingClientRect().top;
      if (text.data.trim() && top < low) cells.push([text, text.data, Math.max(0, top) / low]);
    }
    const born = performance.now();
    const noise = () => NOISE[Math.floor(Math.random() * NOISE.length)];
    const step = now => {
      const t = (now - born) / 520;
      cells.forEach(([node, text, delay]) => {
        const cut = Math.floor(text.length * Math.min(1, Math.max(0, t * 1.7 - delay * 0.7)));
        node.data = text.slice(0, cut) + text.slice(cut).replace(/[\p{L}\p{N}]/gu, noise);
      });
      if (t < 1 && out.isConnected) requestAnimationFrame(step);
      else cells.forEach(([node, text]) => (node.data = text));
    };
    step(born);
  }

  function narrow(pre) {
    if (pre.classList.contains('says')) return;
    pre.style.fontSize = '';
    pre.style.whiteSpace = 'pre';
    const size = parseFloat(getComputedStyle(pre).fontSize);
    const ratio = pre.clientWidth / pre.scrollWidth;
    const fit = Math.floor(size * ratio * 10) / 10;
    if (ratio < 1 && fit >= 9) pre.style.fontSize = fit + 'px';
    pre.style.whiteSpace = '';
  }

  addEventListener('resize', () => log.querySelectorAll('article pre').forEach(narrow));

  const ghost = document.getElementById('ghost');

  function haunt(hidden) {
    const picture = document.getElementById('motd').content.querySelector('.dude img');
    if (!picture) return;
    ghost.hidden = hidden;
    if (hidden) return;
    if (!ghost.firstChild) {
      const copy = node('img', { crossOrigin: picture.crossOrigin, src: picture.src, alt: '' });
      ghost.append(copy);
      rain(ghost, copy);
    }
    const box = ghost.getBoundingClientRect();
    ghost.dispatchEvent(new MouseEvent('click', { clientX: box.left + box.width / 2, clientY: box.top + box.height / 2 }));
  }

  function print(out) {
    if (calm.matches) return;
    const text = out.querySelector('article');
    if (text) return decode(text);
    const lines = [...out.querySelectorAll('.facts > *, .ls > a, .grep > p, .help > *, .frames > *')];
    lines.forEach((el, i) => el.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 1, delay: Math.min(i * 22, 700), fill: 'backwards' }));
  }

  const LOST = 'I lost the line to your machine. Start me again with dude guide.';
  const BUSY = 'One at a time, man.';
  const LATE = 'Too late, man. Type it again.';
  const QUIT = "It quit on me, man. Nothing's running.";
  const OK_EXITS = [0, 130];
  function ended({ exit, keyed, text }) {
    if (keyed && OK_EXITS.includes(exit)) return [];
    if (!text) return [say(QUIT)];
    return [node('pre', { className: 'tape live' }, text)];
  }
  const MEAN = "Enter's a no in here. You have to mean it.";
  const send = signal => (path, body) => fetch(path, { method: 'POST', body, signal, credentials: 'same-origin' });
  let running = null;
  let stage = null;
  let early = null;

  function taken() {
    const keys = early?.typed() ?? '';
    early = null;
    return keys;
  }

  function land() {
    if (!early) return;
    taken().split('\r').forEach((text, n) => {
      if (n) enter();
      input.value = termLine(text);
      look();
    });
  }

  function heard(res) {
    if (res.headers.get('Run')) return res;
    if (res.status === 200) land();
    else taken();
    return res;
  }

  function raised() {
    const [panes, status] = ['panes', 'status'].map(id => document.getElementById(id));
    const { fontFamily, fontSize } = getComputedStyle(log);
    const font = { fontFamily, fontSize: parseFloat(fontSize) };
    const shell = document.getElementById('shell');
    return termStage(shell, panes, [screen, tree, status], font, taken());
  }

  async function opened(post, res) {
    stage = raised();
    const result = await termRun(post, res, stage);
    stage = null;
    input.focus({ preventScroll: true });
    return result;
  }

  function piece(entry) {
    let out = null;
    let raw = '';
    return text => {
      if (!text) return;
      if (!out) {
        out = node('pre', { className: 'tape live' });
        entry.append(out);
      }
      raw += text;
      out.replaceChildren(...paint(raw));
      follow(out);
    };
  }

  const echo = (front, words) => node('p', { className: 'echo' }, node('span', {}, front), ' ' + words);

  function echoed(command) {
    const entry = node('div', { className: 'entry' }, echo(ps(), command));
    log.append(entry);
    return entry;
  }

  function ask(entry, command, { question, code }) {
    taken();
    clear();
    asked = { entry, command, question, code };
    form.classList.add('asks');
  }

  function told(words) {
    const { entry, question } = asked;
    entry.append(echo(question, words));
    asked = null;
    back = past.length;
    form.classList.remove('asks');
    clear();
    draw();
    follow(entry);
  }

  const quit = () => asked && told('');

  function answered(words) {
    const { entry, command, code } = asked;
    told(words);
    if (words === 'y') return ran(entry, command, code);
    if (!words) entry.append(say(MEAN));
    follow(entry);
  }

  async function ran(entry, command, code) {
    running = new AbortController();
    early = termEarly(input);
    const { signal } = running;
    signal.addEventListener('abort', () => (entry.append(line('^C')), follow(entry)));
    signal.addEventListener('abort', land);
    const put = piece(entry);
    const cols = liveCols(log.clientWidth, parseFloat(getComputedStyle(log).fontSize) * 0.6);
    const post = send(signal);
    const first = (path, body) => post(path, body).then(heard);
    const print = text => signal.aborted || put(text);
    const open = res => opened(post, res);
    const result = await liveRun(first, command, cols, print, open, code).catch(() => 'stopped');
    if (signal.aborted) return;
    if (result.question) ask(entry, command, result);
    land();
    running = null;
    if (result.refused) entry.append(say(result.refused));
    if (result === 'busy') entry.append(say(BUSY));
    if (result === 'late') entry.append(say(LATE));
    if (result.exit !== undefined) entry.append(...ended(result));
    if (result === 'lost' || result === 'stopped') entry.append(say(LOST));
    draw();
    follow(entry);
  }

  function sent(command) {
    const entry = echoed(command);
    if (!running) return ran(entry, command);
    entry.append(say(BUSY));
    follow(entry);
  }

  const picked = () => !getSelection().isCollapsed || input.selectionStart !== input.selectionEnd;

  function drop() {
    if (asked) return told(input.value + '^C');
    const entry = echoed(input.value + '^C');
    back = past.length;
    clear();
    follow(entry);
  }

  function stop(e) {
    if (!live || stage || !on() || !isStop(e) || picked()) return;
    e.preventDefault();
    if (!running) return drop();
    running.abort();
    running = null;
  }

  function run(text, address = true) {
    quit();
    const command = text.trim();
    if (command.startsWith('/')) {
      input.value = command;
      look();
      return input.focus({ preventScroll: true });
    }
    if (seeking) clear();
    if (command === 'split') return split(tree.hidden);
    if (command === 'clear') { log.replaceChildren(); noted = false; return draw(); }
    if (['exit', 'classic', 'blue'].includes(command)) return document.querySelector('[data-pick="classic"]').click();
    const entry = node('div', { className: 'entry' }, echo(ps(), command));
    if (command) {
      const [out, id] = answer(command);
      entry.append(out);
      if (id && address && location.hash !== '#' + id) history.pushState(null, '', '#' + id);
    }
    log.append(entry);
    if (command === 'home') tell();
    while (log.children.length > 30) log.firstChild.remove();
    draw();
    entry.querySelectorAll('article pre').forEach(narrow);
    print(entry);
    const hero = entry.querySelector('.motd');
    const picture = hero?.querySelector('.dude img');
    if (picture) rain(hero, picture);
    haunt(Boolean(hero));
    screen.scrollTop += entry.getBoundingClientRect().top - screen.getBoundingClientRect().top - 12;
    if (touch.matches) document.activeElement?.closest('[data-run]')?.blur();
    else input.focus({ preventScroll: true });
  }

  let seeking = false;
  let peek = false;

  function result(hit) {
    const unit = find(hit.chapter);
    const a = link(`cat ${path(unit)}`, node('span', { className: 'where' }, `${file(unit)}:${hit.number}`), 'hit');
    a.dataset.at = hit.id;
    a.append(finder.show(hit.line, 'line'));
    return node('li', {}, a);
  }

  function look() {
    if (asked || early) return;
    const on = input.value.startsWith('/');
    const word = input.value.slice(1);
    if (!on && !seeking) return;
    if (on && !seeking) peek = tree.hidden;
    seeking = on;
    tree.hidden = on ? false : peek;
    const found = finder.find(on ? word : '');
    if (!on || finder.blank(word)) {
      plant();
      return draw();
    }
    tree.replaceChildren(found.length ? node('ul', {}, ...found.map(result)) : line(finder.none(word)));
    tree.scrollTop = 0;
  }

  function clear() {
    input.value = '';
    look();
  }

  function open(target) {
    clear();
    run(target.dataset.run);
    const entry = log.lastElementChild;
    const spot = entry.querySelector(`[data-at="${target.dataset.at}"]`);
    if (spot) screen.scrollTop += spot.getBoundingClientRect().top - screen.getBoundingClientRect().top - 12;
  }

  let woken = false;

  function wake(then) {
    const lines = ['Wake up, dude...', 'The shell has you.', 'Follow the white russian.'];
    const out = node('p', { className: 'wake' });
    const shell = document.getElementById('shell');
    const script = lines.flatMap((text, i) => [...[...text].map((_, n) => [text.slice(0, n + 1), 38]), [text, i === 2 ? 650 : 420]]);
    let timer = null;
    const stop = e => {
      const button = e?.target.closest?.('.themes, #tale');
      if (button && e.type === 'keydown') return;
      clearTimeout(timer);
      if (e?.type === 'click' && !button) e.stopPropagation();
      removeEventListener('keydown', stop, true);
      removeEventListener('click', stop, true);
      shell.classList.remove('waking');
      out.remove();
      if (on()) then();
    };
    const next = () => {
      if (!script.length || !on()) return stop();
      const [text, rest] = script.shift();
      out.textContent = text;
      timer = setTimeout(next, rest);
    };
    shell.classList.add('waking');
    shell.append(out);
    addEventListener('keydown', stop, true);
    addEventListener('click', stop, true);
    next();
  }

  function start() {
    if (!on()) return;
    if (stage) return stage.focus();
    log.replaceChildren();
    here = null;
    const first = runFor(location.hash.slice(1));
    if (first !== 'home') tell();
    if (first === 'home' && !calm.matches && !woken) wake(() => (here ? null : run(first, false)));
    else run(first, false);
    woken = true;
  }

  function complete() {
    if (asked) return;
    if ((reel || live) && isLive(input.value)) return;
    const words = input.value.split(' ');
    const word = words.pop().toLowerCase();
    const pool = words.length ? units.map(path) : names.concat(units.map(path));
    const found = pool.filter(n => n.startsWith(word) || n.split('/').pop().startsWith(word)).filter(n => n);
    if (found.length === 1) input.value = [...words, found[0]].join(' ');
    else if (found.length) log.append(node('div', { className: 'entry' }, echo(ps(), input.value), line(found.join('  '))));
    form.scrollIntoView({ block: 'nearest' });
  }

  function enter() {
    const text = input.value;
    if (early) return early.typed('\r');
    if (asked) return answered(text);
    if (seeking) {
      const first = tree.querySelector('.hit');
      return first && open(first);
    }
    if (text.trim()) past.push(text);
    back = past.length;
    input.value = '';
    if (live && isLive(text)) return sent(text.trim());
    run(text);
  }

  form.addEventListener('submit', e => {
    e.preventDefault();
    enter();
  });

  input.addEventListener('paste', e => {
    if (!early) return;
    e.preventDefault();
    early.typed(termPlain(e.clipboardData.getData('text/plain')));
  });

  input.addEventListener('keydown', e => {
    if (early && (!e.ctrlKey || TERM_BYTES[e.key])) return early.take(e);
    const page = screen.clientHeight * 0.9;
    if (e.key === 'Escape' && seeking) clear();
    else if (e.key === 'Tab' && (asked || input.value) && !e.shiftKey) complete();
    else if (e.key === 'ArrowUp' || e.key === 'ArrowDown') {
      back = Math.max(0, Math.min(past.length, back + (e.key === 'ArrowUp' ? -1 : 1)));
      input.value = past[back] ?? '';
    } else if (e.key === 'PageDown' || (e.key === ' ' && !input.value)) screen.scrollBy(0, e.shiftKey ? -page : page);
    else if (e.key === 'PageUp') screen.scrollBy(0, -page);
    else if (e.key === 'l' && e.ctrlKey) run('clear');
    else if (e.key === 'b' && e.ctrlKey) run('split');
    else return;
    e.preventDefault();
  });

  function typed(command) {
    quit();
    land();
    input.value = command;
    look();
    input.focus({ preventScroll: true });
    form.scrollIntoView({ block: 'nearest' });
    input.setSelectionRange(command.length, command.length);
  }

  document.getElementById('shell').addEventListener('click', e => {
    e.stopPropagation();
    const put = e.target.closest('[data-put]');
    const fill = put && putFill(put.dataset.put, getSelection().isCollapsed);
    if (fill) return typed(fill);
    const target = e.target.closest('[data-run]');
    if (target) {
      if (e.metaKey || e.ctrlKey || e.shiftKey) return;
      e.preventDefault();
      if (target.dataset.run === 'grep') {
        quit();
        land();
        input.value = 'grep ';
        look();
        return input.focus();
      }
      return target.dataset.at ? open(target) : run(target.dataset.run);
    }
    if (!e.target.closest('a') && !touch.matches && getSelection().isCollapsed) input.focus({ preventScroll: true });
  });

  document.getElementById('shell').addEventListener('keydown', e => {
    const put = e.target.closest('[data-put]');
    if (!put || !['Enter', ' '].includes(e.key)) return;
    e.preventDefault();
    typed(putFill(put.dataset.put, true));
  });

  document.addEventListener('keydown', e => {
    if (!on() || e.target === input || stage || e.ctrlKey || e.metaKey || e.altKey) return;
    if (e.key.length === 1 && e.key !== ' ') input.focus({ preventScroll: true });
  });
  document.addEventListener('keydown', e => {
    if (on() && stage && !e.metaKey && !e.target.closest('button')) stage.focus();
  });
  document.addEventListener('keydown', stop);
  input.addEventListener('input', look);
  addEventListener('popstate', () => on() && !stage && run(runFor(location.hash.slice(1)), false));
  document.addEventListener('themed', start);
  plant();
  let saved = null;
  try {
    saved = localStorage.getItem('book_split');
  } catch (e) {}
  split(saved === 'on' && !matchMedia('(max-width: 700px)').matches);
  start();
})();
} catch (e) {
  console.error(e);
}
try {
(() => {
  const root = document.documentElement;
  const buttons = [...document.querySelectorAll('.themes button')];

  function save(name) {
    try {
      localStorage.setItem('book_theme', name);
    } catch (e) {}
  }

  function pick(name, byKey) {
    if (name === 'matrix') root.dataset.theme = 'matrix';
    else delete root.dataset.theme;
    document.dispatchEvent(new Event('themed'));
    save(name);
    if (byKey) buttons.find(b => b.dataset.pick !== name).focus();
  }

  buttons.forEach(b => b.addEventListener('click', e => pick(b.dataset.pick, !e.detail)));
  const now = root.dataset.theme === 'matrix' ? 'matrix' : 'classic';
  if (location.search === '?' + now) {
    save(now);
    history.replaceState(null, '', location.pathname + location.hash);
  }
})();
} catch (e) {
  console.error(e);
}
});
