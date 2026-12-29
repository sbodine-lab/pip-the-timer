// Everything on this page that moves. Nothing here is saved or sent anywhere.
const $ = s => document.querySelector(s), all = s => [...document.querySelectorAll(s)], calm = matchMedia('(prefers-reduced-motion: reduce)');
const wait = ms => new Promise(r => setTimeout(r, calm.matches ? 0 : ms));

// Eyes follow the pointer, and blink now and then.
const faces = all('.pip, .eyes'); let look, spot;
addEventListener('pointermove', e => {
  spot = e; look ??= requestAnimationFrame(() => {
    look = null;
    for (const f of faces) {
      if (f.closest('.carrier')) continue;
      const r = f.getBoundingClientRect(); if (r.bottom < -200 || r.top > innerHeight + 200) continue;
      const x = spot.clientX - r.left - r.width / 2, y = spot.clientY - r.top - r.height / 2, d = Math.hypot(x, y) || 1, k = Math.min(1, d / 260);
      f.style.setProperty('--x', x / d * k); f.style.setProperty('--y', y / d * k);
    }
  });
}, { passive: true });
if (!calm.matches) setInterval(() => { if (document.hidden) return; faces.forEach(f => f.classList.add('blink')); setTimeout(() => faces.forEach(f => f.classList.remove('blink')), 130); }, 4300);

// The timer.
const pip = $('#pip'), form = $('#timer'), field = $('#time'), left = $('#left'), bar = $('#bar'), go = form.querySelector('button'), title = document.title;
const rock = (el, a = 9) => calm.matches || el.animate([0, a, -a * .7, a * .4, -a * .2, 0].map(r => ({ rotate: r + 'deg' })), { duration: 900, easing: 'ease-out' });
pip.onclick = () => { rock(pip); pip.classList.add('glad'); setTimeout(() => running || pip.classList.remove('glad'), 1100); };
const samples = ['25 write the intro', '45 problem set', 'until 3pm cover letter']; let shown = 0, running = null;
setInterval(() => { if (!running && document.activeElement !== field) field.placeholder = samples[++shown % samples.length]; }, 3200);
function read(s) {
  s = s.trim().toLowerCase(); let m;
  if (m = s.match(/^until (\d{1,2})(?::(\d\d))?\s*(am|pm)?/)) {
    let h = +m[1]; if (h > 23) return; if (m[3]) h = h % 12 + (m[3] === 'pm' ? 12 : 0);
    const t = new Date(); t.setHours(h, +(m[2] || 0), 0, 0); if (t <= Date.now() && !m[3] && h < 12) t.setHours(h + 12); if (t <= Date.now()) t.setDate(t.getDate() + 1); return (t - Date.now()) / 1000;
  }
  if (m = s.match(/^(\d+)\s*h(?:ours?|rs?)?\s*(\d+)?/)) return m[1] * 3600 + (m[2] || 0) * 60;
  if (m = s.match(/^(\d+)\s*(s(?:ec(?:onds?)?)?\b)?/)) return m[1] * (m[2] ? 1 : 60);
}
const face = s => { s = Math.max(0, Math.ceil(s)); const h = Math.floor(s / 3600), p = n => String(n).padStart(2, '0'); return (h ? h + ':' + p(Math.floor(s / 60) % 60) : Math.floor(s / 60)) + ':' + p(s % 60); };
function rest(words) { clearInterval(running?.tick); running = null; left.hidden = true; field.hidden = false; go.textContent = 'Start'; bar.style.scale = '0 1'; document.title = title; if (words) { field.value = ''; field.placeholder = words; } }
form.onsubmit = e => {
  e.preventDefault(); if (running) return rest();
  const total = read(field.value || field.placeholder);
  if (!total || total > 86400) { form.classList.remove('no'); void form.offsetWidth; form.classList.add('no'); field.value = ''; field.placeholder = 'Try 25 or until 3pm'; return field.focus(); }
  const end = Date.now() + total * 1000, step = () => {
    const s = (end - Date.now()) / 1000; if (s <= 0) { rest('Done. Nice work.'); pip.classList.add('glad'); rock(pip, 14); return setTimeout(() => pip.classList.remove('glad'), 4000); }
    left.textContent = face(s); document.title = face(s) + ' Pip'; bar.style.scale = s / total + ' 1';
  };
  running = { tick: setInterval(step, 250) }; field.hidden = true; left.hidden = false; go.textContent = 'Stop'; rock(pip, 5); step();
};

// A break ends, and Pip brings the pointer back.
const stage = $('#stage'), man = $('#carrier'), arrow = $('#pointer'), film = $('.video'), essay = $('.essay'), typed = $('#typed'), last = typed.textContent, mouth = man.querySelector('q'), him = man.querySelector('.pip'); let take = 0;
async function play() {
  const me = ++take, on = () => me === take, W = stage.clientWidth, H = stage.clientHeight, w = man.offsetWidth, still = calm.matches;
  const a = [film.offsetWidth * .56, film.offsetHeight * .56], z = [essay.offsetLeft + essay.offsetWidth * .84, H - w * .42], put = (el, x, y) => el.style.transform = `translate(${x}px, ${y}px)`;
  for (const el of [man, arrow]) el.getAnimations().forEach(n => n.cancel());
  film.classList.add('on'); film.classList.remove('off'); essay.classList.add('off'); essay.classList.remove('on'); typed.textContent = still ? last : ''; mouth.style.opacity = 0; man.style.opacity = 0; put(arrow, ...a);
  const move = async (from, to, ms, both, hop) => {
    const path = Array.from({ length: 25 }, (_, i) => { const k = i / 24, e = k < .5 ? 2 * k * k : 1 - (2 - 2 * k) ** 2 / 2; return [from[0] + (to[0] - from[0]) * e, from[1] + (to[1] - from[1]) * e - Math.abs(Math.sin(k * Math.PI * hop)) * 26]; });
    const o = { duration: still ? 0 : ms, fill: 'forwards' }, run = man.animate(path.map(([x, y]) => ({ transform: `translate(${x - w * .5}px, ${y - w * .1}px)` })), o); if (both) arrow.animate(path.map(([x, y]) => ({ transform: `translate(${x}px, ${y}px)` })), o); await run.finished.catch(() => {});
  };
  await wait(900); if (!on()) return;
  man.style.opacity = 1; him.style.setProperty('--x', -1); await move([W + w, a[1] + 10], a, 1300, false, 3); if (!on()) return;
  mouth.style.opacity = 1; rock(him, 7); await wait(1100); if (!on()) return;
  him.style.setProperty('--x', 1); essay.classList.remove('off'); essay.classList.add('on'); film.classList.remove('on'); film.classList.add('off');
  await move(a, z, 1900, true, 4); if (!on()) return;
  him.style.setProperty('--x', -.6); him.style.setProperty('--y', -.6); mouth.style.opacity = 0;
  for (let i = 1; i <= last.length && !still; i++) { if (!on()) return; typed.textContent = last.slice(0, i); await wait(28); }
}
$('#replay').onclick = play;
new IntersectionObserver((es, o) => es.some(e => e.isIntersecting) && (o.disconnect(), play()), { threshold: .35 }).observe(stage);

// The town. Each press is a finished session, or a few.
const view = $('#view'), up = $('#up'), build = $('#build'), names = ['', 'Coffee cart', 'The cube', 'Movie palace', 'Main hall', 'Law quad', 'Bell tower', 'Football stadium'], kind = () => innerWidth <= 700 ? 'tall' : 'wide'; let step = 2;
const fetchNext = () => { if (step < 7) new Image().src = `img/${kind()}-${step + 1}.webp`; };
new IntersectionObserver((es, o) => es.some(e => e.isIntersecting) && (o.disconnect(), fetchNext()), { rootMargin: '600px' }).observe(view);
build.onclick = async () => {
  if (step === 7) return $('#free').scrollIntoView();
  step++; const p = view.lastElementChild.cloneNode(true), img = p.querySelector('img'); p.querySelector('source').srcset = `img/tall-${step}.webp`; img.src = `img/wide-${step}.webp`; img.loading = 'eager'; p.className = 'new';
  await img.decode().catch(() => {}); view.append(p); setTimeout(() => { while (view.children.length > 1 && view.firstElementChild !== p && !calm.matches) view.firstElementChild.remove(); }, 800);
  up.textContent = names[step] + ' is up'; up.hidden = false; if (step === 7) build.textContent = 'The rest is in the app'; fetchNext();
};

// The day goes by.
const sky = $('#sky'), hour = $('#hour'), clock = $('#oclock'), words = $('#words'), mine = sky.querySelector('.pip');
const looks = [[13, '#7fb8f5', '#e2f3ff', '#8fca7d', '#fff6d2'], [16, '#86b2ee', '#ffe9cf', '#8cc27a', '#fff0b8'], [18, '#8c86cf', '#ffb58f', '#6f9a72', '#ffd18a'], [19.5, '#4a4590', '#e98a8f', '#466a66', '#ff9d74'], [21, '#1d1f4d', '#4d4a8c', '#27404a', '#ff9d74']];
const says = [[14.5, 'Hi. Whenever you’re ready.'], [16, 'It’s almost 3. Want to do one now?'], [18, 'It’s almost 5. One now makes for an easier evening.'], [20.5, 'It’s 7. A short one still counts.'], [99, 'That’s it for today. Go rest.']];
const mix = (a, b, k) => 'rgb(' + [1, 3, 5].map(i => Math.round(parseInt(a.slice(i, i + 2), 16) * (1 - k) + parseInt(b.slice(i, i + 2), 16) * k)) + ')';
hour.oninput = () => {
  const h = +hour.value, i = Math.max(0, looks.findLastIndex(l => l[0] <= h)), a = looks[i], b = looks[Math.min(i + 1, looks.length - 1)], k = a === b ? 0 : (h - a[0]) / (b[0] - a[0]);
  ['a', 'b', 'g', 's'].forEach((n, j) => sky.style.setProperty('--' + n, mix(a[j + 1], b[j + 1], k))); sky.style.setProperty('--t', (h - 13) / 8);
  const t = `${Math.floor(h) % 12 || 12}:${String(h % 1 * 60).padStart(2, '0')} PM`, w = says.find(s => h < s[0])[1]; clock.value = t; hour.setAttribute('aria-valuetext', t);
  if (words.textContent !== w) { words.textContent = w; rock(mine, 4); } mine.classList.toggle('shut', h >= 20.5);
};
hour.oninput();
