(() => {
  const book = document.getElementById('book');
  const pages = [...book.querySelectorAll(':scope > .page')];
  const phone = matchMedia('(max-width: 700px)');
  const calm = matchMedia('(prefers-reduced-motion: reduce)');
  let starts = [];
  let current = 0;
  let shown = null;
  let anims = [];
  let term = null;
  let down = null;
  let touch = null;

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
    if (animate && from !== null && from !== start && !calm.matches) spinPages(old, next, start > from);
    document.dispatchEvent(new Event('opened'));
  }

  function sync(method) {
    const hash = term ? '#' + term : '#' + pages.slice(current).find(p => p.id).id;
    if (location.hash !== hash) history[method](null, '', hash);
  }

  function show(hash, animate) {
    const id = hash.slice(1);
    const el = document.getElementById(id);
    const page = pages.find(p => p === el || p.contains(el));
    term = page && page !== el ? id : null;
    current = page ? pages.indexOf(page) : 0;
    paint(animate);
    if (term) page.querySelector('.text').scrollTop = el.offsetTop;
  }

  function go(k) {
    if (k < 0 || k >= starts.length || k === opening()) return;
    term = null;
    current = starts[k];
    paint(true);
    sync('pushState');
  }

  const turn = d => go(opening() + d);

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
    if (!inBook) return;
    if (opening() === 0) return turn(1);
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
