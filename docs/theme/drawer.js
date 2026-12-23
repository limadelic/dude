(() => {
  const aside = document.getElementById('drawer');
  const button = aside.querySelector('button');
  const panel = document.getElementById('drawer_panel');
  const scrim = aside.querySelector('.scrim');
  const isOpen = () => aside.classList.contains('open');

  function mark() {
    const pages = [...document.querySelectorAll('#book > .page')];
    const at = pages.findIndex(p => p.classList.contains('open'));
    const end = pages.indexOf(document.getElementById(panel.dataset.end));
    const links = [...panel.querySelectorAll('.list a')];
    const past = links.filter(a => {
      const i = pages.indexOf(document.getElementById(a.hash.slice(1)));
      return i <= at && i < end;
    });
    links.forEach(a => a.removeAttribute('aria-current'));
    past.at(-1)?.setAttribute('aria-current', 'page');
  }

  function openIt() {
    aside.classList.add('open');
    panel.inert = false;
    button.setAttribute('aria-expanded', 'true');
    (panel.querySelector('[aria-current]') ?? panel).focus();
  }

  function close(entry) {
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
