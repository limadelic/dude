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
