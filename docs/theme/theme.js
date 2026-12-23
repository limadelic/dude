(() => {
  const root = document.documentElement;
  const buttons = [...document.querySelectorAll('.themes button')];

  function mark(name) {
    buttons.forEach(b => b.setAttribute('aria-pressed', String(b.dataset.pick === name)));
  }

  function pick(name) {
    if (name === 'matrix') root.dataset.theme = 'matrix';
    else delete root.dataset.theme;
    mark(name);
    try {
      localStorage.setItem('book_theme', name);
    } catch (e) {}
  }

  buttons.forEach(b => b.addEventListener('click', () => pick(b.dataset.pick)));
  mark(root.dataset.theme === 'matrix' ? 'matrix' : 'classic');
})();
