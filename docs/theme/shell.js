(() => {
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

  const units = [];
  let dir = '';
  document.querySelectorAll('#book > .page[id]').forEach(page => {
    const text = page.querySelector(':scope > .text');
    const kind = ['part', 'pattern', 'preface', 'map', 'glossary', 'index'].find(k => page.classList.contains(k));
    if (!text || !kind) return;
    const id = slug(page.id);
    const last = units.at(-1);
    if (last?.id === id) return last.texts.push(text);
    if (kind === 'part') dir = id;
    else if (kind !== 'pattern') dir = '';
    units.push({ id, kind, dir: kind === 'part' ? '' : dir, texts: [text] });
  });

  const files = units.filter(u => u.kind !== 'part');
  const parts = units.filter(u => u.kind === 'part');
  const path = u => (u.dir ? u.dir + '/' : '') + u.id + (u.kind === 'part' ? '/' : '.md');
  const names = ['help', 'ls', 'cat', 'cd', 'next', 'prev', 'grep', 'man', 'home', 'split', 'clear', 'exit'];
  const terms = new Map([...document.querySelectorAll('#book dt[id]')].map(dt => [dt.id, dt]));

  let cwd = '';
  let here = null;
  let past = [];
  let back = 0;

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
    const unit = units.find(u => u.id === slug(id));
    if (unit) return unit.kind === 'part' ? `ls ${unit.id}` : `cat ${path(unit)}`;
    return slug(id) === 'contents' ? 'ls' : 'home';
  }

  function clean(el) {
    const copy = el.cloneNode(true);
    copy.removeAttribute('id');
    copy.querySelectorAll('[id]').forEach(x => x.removeAttribute('id'));
    copy.querySelectorAll('.number').forEach(x => x.remove());
    copy.querySelectorAll('a[href^="#"]').forEach(a => (a.dataset.run = runFor(a.hash.slice(1))));
    return copy;
  }

  const listing = list => node('div', { className: 'ls' }, ...list.map(u =>
    link(u.kind === 'part' ? `ls ${u.id}` : `cat ${path(u)}`, u.kind === 'part' ? u.id + '/' : u.id + '.md', u.kind === 'part' ? 'dir' : 'file')));

  function cat(unit) {
    const body = unit.texts.flatMap(t => [...t.children].map(clean));
    if (body[0]?.tagName !== 'H1') body.unshift(node('h1', {}, unit.id[0].toUpperCase() + unit.id.slice(1).replace(/_/g, ' ')));
    const out = node('article', {}, ...body);
    const i = files.indexOf(unit);
    const next = files[i + 1];
    if (next) out.append(node('p', { className: 'more' }, '-- EOF -- ', link('next', `next: ${path(next)}`)));
    return out;
  }

  function motd() {
    const out = document.getElementById('motd').content.cloneNode(true);
    const count = { patterns: files.filter(u => u.dir === 'patterns').length, agents: files.filter(u => u.dir === 'agents').length, terms: terms.size };
    Object.entries(count).forEach(([key, n]) => (out.querySelector(`[data-fact="${key}"]`).textContent = n));
    out.querySelector('.facts').append(line('Tap a name or type a command. ', link('help', 'help'), ' lists them.'), listing(parts.concat(files.filter(u => !u.dir))));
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

  const FORTUNES = ['Yeah, well, that is just, like, your opinion, man.', 'Sometimes you eat the bar, and sometimes the bar eats you.', 'A silo that asks is a silo that does not abide.', 'Strikes and gutters, ups and downs.', 'There is no spoon. There is a white russian.'];
  const quote = text => () => line(text);
  const EGGS = {
    abide: quote('The dude abides.'),
    whoami: quote('the human'),
    bowl,
    rug: () => node('div', {}, node('pre', { className: 'rug' }, RUG.join('\n')), line('It really ties the shell together.')),
    fortune: () => line(FORTUNES[Math.floor(Math.random() * FORTUNES.length)]),
    ps: () => node('div', { className: 'ps' }, line('  PID  SILO'), ...files.filter(u => u.dir === 'agents').map((u, i) => line(String(1998 + i * 7).padStart(5) + '  ', link(`cat ${path(u)}`, '@' + u.id)))),
    rm: quote('rm: not allowed here. Use mv to /tmp, man.'),
    sudo: quote('Careful, man, there is a beverage here.'),
    vim: quote('You are out of your element. This shell is read-only.'),
    emacs: quote('This aggression will not stand, man.'),
    red: () => line('You stay in the shell. ', link('ls patterns', 'ls patterns')),
    pwd: () => line('/home/dude' + (cwd ? '/' + cwd : '')),
    date: () => line(new Date().toString()),
    uptime: quote('up since 1998, load average: 0.00, 0.00, 0.00'),
  };

  function grep(word) {
    if (!word) return line('usage: grep word');
    const low = word.toLowerCase();
    const hits = files.filter(u => !['index', 'map'].includes(u.kind)).flatMap(u => u.texts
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

  function step(d) {
    const i = files.indexOf(here);
    return files[i < 0 ? (d > 0 ? 0 : -1) : i + d];
  }

  const help = () => node('dl', { className: 'help' }, ...[
    ['ls', 'list the files'], ['ls patterns', 'list one folder'], ['cat nags', 'read a file'],
    ['next', 'read the next file'], ['prev', 'read the file before'], ['grep silo', 'find a word'],
    ['man riley', 'explain a term'], ['split', 'open or close the file pane'], ['home', 'go to the start'], ['clear', 'clean the screen'], ['exit', 'take the blue pill'], ['bowl', 'mark it zero'],
  ].flatMap(([run, text]) => [node('dt', {}, link(run, run)), node('dd', {}, text)]));

  function answer(text) {
    const [name, ...rest] = text.split(/\s+/);
    const word = rest.join(' ');
    const unit = find(word || name);
    if (Object.hasOwn(EGGS, name)) return [EGGS[name](word)];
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
      return [listing(folder ? files.filter(u => u.dir === folder) : parts.concat(files.filter(u => !u.dir))), folder || 'contents'];
    }
    if (name === 'grep') return [grep(word)];
    if (name === 'man') {
      const page = man(word);
      return page ? [page, 'term_' + word.toLowerCase().replace(/[ -]/g, '_')] : [line(`No manual entry for ${word || 'nothing'}`)];
    }
    const target = name === 'next' ? step(1) : name === 'prev' ? step(-1) : unit;
    if (['next', 'prev'].includes(name) && !target) return [line(`${name}: no more files`)];
    if (name === 'cat' && !word) return [line('usage: cat file')];
    if (name === 'cat' && !target) return [line(`cat: ${word}: No such file or directory`)];
    if (name !== 'cat' && !['next', 'prev'].includes(name) && (word || !target)) return [line(`dude: command not found: ${name}`)];
    if (target.kind === 'part') return name === 'cat' ? [line(`cat: ${word}: Is a directory`)] : answer(`ls ${target.id}`);
    here = target;
    return [cat(target), target.id];
  }

  const twigs = list => list.map((u, i) => [i === list.length - 1 ? '└── ' : '├── ', u, i === list.length - 1 ? '    ' : '│   ']);

  function plant() {
    const row = (stem, u) => {
      const a = link(u.kind === 'part' ? `ls ${u.id}` : `cat ${path(u)}`, u.id + (u.kind === 'part' ? '/' : '.md'), u.kind === 'part' ? 'dir' : 'file');
      a.dataset.id = u.id;
      return node('li', {}, node('span', { ariaHidden: 'true' }, stem), a);
    };
    const top = twigs(parts.concat(files.filter(u => !u.dir)));
    tree.replaceChildren(node('p', {}, link('home', '~', 'dir')), node('ul', {}, ...top.flatMap(([stem, u, pad]) =>
      [row(stem, u), ...twigs(files.filter(f => u.kind === 'part' && f.dir === u.id)).map(([twig, f]) => row(pad + twig, f))])));
  }

  function split(open) {
    tree.hidden = !open;
    document.querySelector('[data-run="split"]').setAttribute('aria-pressed', String(open));
    try {
      localStorage.setItem('book_split', open ? 'on' : 'off');
    } catch (e) {}
    draw();
  }

  function draw() {
    label.textContent = ps();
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
    pre.style.whiteSpace = 'pre';
    const size = parseFloat(getComputedStyle(pre).fontSize);
    const ratio = pre.clientWidth / pre.scrollWidth;
    if (ratio < 1) pre.style.fontSize = Math.max(9, Math.floor(size * ratio * 10) / 10) + 'px';
    if (pre.scrollWidth > pre.clientWidth) pre.style.whiteSpace = '';
  }

  const ghost = document.getElementById('ghost');

  function haunt(hidden) {
    const picture = document.getElementById('motd').content.querySelector('.dude img');
    if (!picture) return;
    ghost.hidden = hidden;
    if (hidden) return;
    if (!ghost.firstChild) {
      const copy = node('img', { src: picture.src, alt: '' });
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

  function run(text, address = true) {
    const command = text.trim();
    if (command === 'split') return split(tree.hidden);
    if (command === 'clear') { log.replaceChildren(); return draw(); }
    if (['exit', 'classic', 'blue'].includes(command)) return document.querySelector('[data-pick="classic"]').click();
    const echo = node('p', { className: 'echo' }, node('span', {}, ps()), ' ' + command);
    const entry = node('div', { className: 'entry' }, echo);
    if (command) {
      const [out, id] = answer(command);
      entry.append(out);
      if (id && address && location.hash !== '#' + id) history.pushState(null, '', '#' + id);
    }
    log.append(entry);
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

  let woken = false;

  function wake(then) {
    const lines = ['Wake up, dude...', 'The shell has you.', 'Follow the white russian.'];
    const out = node('p', { className: 'wake' });
    const shell = document.getElementById('shell');
    const script = lines.flatMap((text, i) => [...[...text].map((_, n) => [text.slice(0, n + 1), 38]), [text, i === 2 ? 650 : 420]]);
    let timer = null;
    const stop = e => {
      clearTimeout(timer);
      if (e?.type === 'click' && !e.target.closest('.themes')) e.stopPropagation();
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
    log.replaceChildren();
    here = null;
    const first = runFor(location.hash.slice(1));
    if (first === 'home' && !calm.matches && !woken) wake(() => run(first, false));
    else run(first, false);
    woken = true;
  }

  function complete() {
    const words = input.value.split(' ');
    const word = words.pop().toLowerCase();
    const pool = words.length ? units.map(path) : names.concat(units.map(path));
    const found = pool.filter(n => n.startsWith(word) || n.split('/').pop().startsWith(word)).filter(n => n);
    if (found.length === 1) input.value = [...words, found[0]].join(' ');
    else if (found.length) log.append(node('div', { className: 'entry' }, node('p', { className: 'echo' }, node('span', {}, ps()), ' ' + input.value), line(found.join('  '))));
    form.scrollIntoView({ block: 'nearest' });
  }

  form.addEventListener('submit', e => {
    e.preventDefault();
    const text = input.value;
    if (text.trim()) past.push(text);
    back = past.length;
    input.value = '';
    run(text);
  });

  input.addEventListener('keydown', e => {
    const page = screen.clientHeight * 0.9;
    if (e.key === 'Tab' && input.value && !e.shiftKey) complete();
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

  document.getElementById('shell').addEventListener('click', e => {
    e.stopPropagation();
    const target = e.target.closest('[data-run]');
    if (target) {
      if (e.metaKey || e.ctrlKey || e.shiftKey) return;
      e.preventDefault();
      if (target.dataset.run === 'grep') {
        input.value = 'grep ';
        return input.focus();
      }
      return run(target.dataset.run);
    }
    if (!e.target.closest('a') && !touch.matches && getSelection().isCollapsed) input.focus({ preventScroll: true });
  });

  document.addEventListener('keydown', e => {
    if (!on() || e.target === input || e.ctrlKey || e.metaKey || e.altKey) return;
    if (e.key.length === 1 && e.key !== ' ') input.focus({ preventScroll: true });
  });
  addEventListener('popstate', () => on() && run(runFor(location.hash.slice(1)), false));
  document.addEventListener('themed', start);
  plant();
  let saved = null;
  try {
    saved = localStorage.getItem('book_split');
  } catch (e) {}
  split(saved === 'on' && !matchMedia('(max-width: 700px)').matches);
  start();
})();
