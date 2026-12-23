(() => {
  const root = document.documentElement;
  const buttons = [...document.querySelectorAll('.themes button')];

  function mark(name) {
    buttons.forEach(b => b.setAttribute('aria-pressed', String(b.dataset.pick === name)));
  }

  function save(name) {
    try {
      localStorage.setItem('book_theme', name);
    } catch (e) {}
  }

  function pick(name) {
    if (name === 'matrix') root.dataset.theme = 'matrix';
    else delete root.dataset.theme;
    mark(name);
    document.dispatchEvent(new Event('themed'));
    save(name);
  }

  buttons.forEach(b => b.addEventListener('click', () => pick(b.dataset.pick)));
  const now = root.dataset.theme === 'matrix' ? 'matrix' : 'classic';
  mark(now);
  if (location.search === '?' + now) {
    save(now);
    history.replaceState(null, '', location.pathname + location.hash);
  }
})();
