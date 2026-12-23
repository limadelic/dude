(() => {
  const book = document.getElementById('book');
  const pages = [...book.querySelectorAll(':scope > .page')];
  const phone = matchMedia('(max-width: 700px)');
  let starts = [];
  let current = 0;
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

  function paint() {
    const k = opening();
    const start = starts[k];
    const end = phone.matches ? start + 1 : (starts[k + 1] ?? pages.length);
    current = start;
    pages.forEach((p, i) => p.classList.toggle('open', i >= start && i < end));
  }

  function sync(method) {
    const hash = term ? '#' + term : '#' + pages.slice(current).find(p => p.id).id;
    if (location.hash !== hash) history[method](null, '', hash);
  }

  function show(hash) {
    const id = hash.slice(1);
    const el = document.getElementById(id);
    const page = pages.find(p => p === el || p.contains(el));
    term = page && page !== el ? id : null;
    current = page ? pages.indexOf(page) : 0;
    paint();
    if (term) page.querySelector('.text').scrollTop = el.offsetTop;
  }

  function go(k) {
    if (k < 0 || k >= starts.length || k === opening()) return;
    term = null;
    current = starts[k];
    paint();
    sync('pushState');
  }

  const turn = d => go(opening() + d);

  function jump(hash) {
    show(hash);
    sync('pushState');
  }

  const step = { ArrowRight: 1, PageDown: 1, ' ': 1, ArrowLeft: -1, PageUp: -1 };

  book.classList.add('bound');
  layout();
  show(location.hash);
  sync('replaceState');

  phone.addEventListener('change', () => {
    layout();
    show(location.hash);
    sync('replaceState');
  });

  window.addEventListener('popstate', () => show(location.hash));

  book.addEventListener('pointerdown', e => {
    down = { x: e.clientX, y: e.clientY, selected: !getSelection().isCollapsed };
  });

  book.addEventListener('click', e => {
    const moved = down && Math.hypot(e.clientX - down.x, e.clientY - down.y) > 8;
    const selected = down?.selected;
    down = null;
    if (moved || selected || !getSelection().isCollapsed) return;
    const link = e.target.closest('a');
    if (link) {
      const href = link.getAttribute('href') || '';
      if (href.startsWith('#') && !(e.metaKey || e.ctrlKey || e.shiftKey || e.button)) {
        e.preventDefault();
        jump(href);
      }
      return;
    }
    if (opening() === 0) return turn(1);
    turn(e.clientX < innerWidth / 2 ? -1 : 1);
  });

  book.addEventListener('touchstart', e => {
    const t = e.changedTouches[0];
    touch = { x: t.clientX, y: t.clientY };
  }, { passive: true });

  book.addEventListener('touchend', e => {
    if (!touch) return;
    const t = e.changedTouches[0];
    const dx = t.clientX - touch.x;
    const dy = t.clientY - touch.y;
    touch = null;
    if (Math.abs(dx) < 50 || Math.abs(dx) < 2 * Math.abs(dy)) return;
    e.preventDefault();
    turn(dx < 0 ? 1 : -1);
  }, { passive: false });

  addEventListener('keydown', e => {
    if (e.metaKey || e.ctrlKey || e.altKey) return;
    if (e.key in step) turn(step[e.key]);
    else if (e.key === 'Home') go(0);
    else if (e.key === 'End') go(starts.length - 1);
    else return;
    e.preventDefault();
  });
})();
