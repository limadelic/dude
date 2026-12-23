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
      ink.drawImage(picture, (at.left - box.left) / W * 4, (at.top - box.top) / H * 4, at.width / W * 4, at.height / H * 4);
      const data = ink.getImageData(0, 0, small.width, small.height).data;
      weight = new Float32Array(cols * rows);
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
