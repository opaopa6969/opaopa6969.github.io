// すべてサンプル内の表示切り替え。実機、管理画面、AI への通信は行わない。
'use strict';

function setupMenu() {
  const button = document.querySelector('#menu');
  const bar = button.closest('.bar');
  const compact = matchMedia('(max-width: 980px)');
  const expanded = () => button.getAttribute('aria-expanded') === 'true';
  const setOpen = open => button.setAttribute('aria-expanded', String(open));
  function resize() {
    setOpen(false);
    button.hidden = !compact.matches;
  }
  resize();
  compact.addEventListener('change', resize);
  button.addEventListener('click', () => setOpen(!expanded()));
  document.addEventListener('click', event => {
    if (!button.contains(event.target)) setOpen(false);
  });
  document.addEventListener('focusin', event => {
    if (!bar.contains(event.target)) setOpen(false);
  });
  document.addEventListener('keydown', event => {
    if (expanded() && event.key === 'Escape') {
      setOpen(false);
      button.focus();
    }
  });
}

// URL の見出しをそのまま使い、共有したリンクや「戻る」でも同じ例を開く。
function switcher(nav, panels, heading) {
  const links = [...nav.querySelectorAll('a')];
  function show(panel) {
    for (const item of panels) item.hidden = item !== panel;
    for (const link of links) {
      if (link.hash === '#' + heading(panel).id) link.setAttribute('aria-current', 'location');
      else link.removeAttribute('aria-current');
    }
  }
  show(panels[0]);
  nav.hidden = false;
  return target => {
    const panel = panels.find(item => heading(item) === target);
    if (panel) show(panel);
  };
}

function setupLinks() {
  const guide = document.querySelector('#guide');
  const example = switcher(document.querySelector('.demo-nav'),
    [...document.querySelectorAll('.example')], panel => panel);
  const shell = switcher(document.querySelector('.platform-nav'),
    [...document.querySelectorAll('.commands')], panel => panel.querySelector('h3'));

  function reveal(hash) {
    let id;
    try { id = decodeURIComponent(hash.slice(1)); } catch { return; }
    const target = document.getElementById(id);
    if (!target) return;
    example(target);
    shell(target);
    if (guide.contains(target)) guide.open = true;
    return target;
  }
  // リンクの既定のスクロールより先に、閉じていた手順を展開する。
  document.addEventListener('click', event => {
    const link = event.target.closest('a[href]');
    if (!link || event.defaultPrevented || event.ctrlKey || event.metaKey || event.altKey || event.shiftKey) return;
    if (link.origin === location.origin && link.pathname === location.pathname) reveal(link.hash);
  });
  window.addEventListener('hashchange', () => reveal(location.hash)?.scrollIntoView());
  reveal(location.hash);
}

function setupGPU() {
  const demo = document.querySelector('#gpu');
  const output = demo.querySelector('.outcome');
  function refresh() {
    const required = Number(demo.querySelector('input:checked').value);
    const names = [];
    // 一つの GPU に載るかを判定する。切断中の端末には測定値を置かない。
    for (const meter of demo.querySelectorAll('progress')) {
      const row = meter.closest('li');
      const missing = required - meter.value;
      row.classList.toggle('available', missing <= 0);
      row.querySelector('.status').textContent = missing > 0 ? missing + ' GiB 不足' : '実行候補';
      if (missing <= 0) names.push(row.querySelector('strong').textContent);
    }
    output.textContent = names.length
      ? required + ' GiB を確保できるのは ' + names.join(' と ') + ' です。'
      : '空きが ' + required + ' GiB 以上の GPU はありません。必要量を下げてみてください。';
  }
  demo.addEventListener('change', refresh);
  refresh();
  demo.querySelector('fieldset').hidden = false;
}

function setupAgents() {
  const demo = document.querySelector('#agents');
  const question = demo.querySelector('.question');
  const answer = demo.querySelector('.answer');
  const original = [question.textContent, answer.textContent];
  function refresh() {
    const decision = demo.querySelector('input:checked').value === 'decision';
    question.textContent = decision ? '今、私が判断すべきことは？' : original[0];
    answer.textContent = decision
      ? '星空図鑑の担当から「星座名の英語検索も今回の公開に含めますか？」と相談が来ています。'
      : original[1];
  }
  demo.addEventListener('change', refresh);
  refresh();
  demo.querySelector('fieldset').hidden = false;
}

function setupRouting() {
  const demo = document.querySelector('#routing');
  const output = demo.querySelector('.outcome');
  const destinations = demo.querySelectorAll('.dest');
  const both = output.textContent;
  function refresh() {
    const active = [];
    demo.querySelectorAll('input').forEach((input, index) => {
      const row = destinations[index];
      row.classList.toggle('available', !input.checked);
      row.querySelector('.status').textContent = input.checked ? '保守中' : '転送先';
      if (!input.checked) active.push(input.value);
    });
    if (active.length === 2) output.textContent = both;
    else if (active.length) output.textContent = '次のリクエストは ' + active[0] + ' だけに届きます。';
    else output.textContent = '転送先がありません。少なくとも 1 台を保守から戻してください。';
  }
  demo.addEventListener('change', refresh);
  refresh();
  demo.querySelector('fieldset').hidden = false;
}

function setupScreens() {
  const dialog = document.querySelector('.preview');
  if (!dialog.showModal) return;
  const image = dialog.querySelector('img');
  for (const link of document.querySelectorAll('.screen-link')) {
    link.setAttribute('aria-haspopup', 'dialog');
    link.addEventListener('click', event => {
      if (event.ctrlKey || event.metaKey || event.altKey || event.shiftKey) return;
      event.preventDefault();
      dialog.querySelector('h2').textContent = link.dataset.title;
      dialog.querySelector('a').href = link.href;
      image.alt = link.dataset.description;
      image.src = link.href;
      dialog.showModal();
    });
  }
  dialog.querySelector('button').addEventListener('click', () => dialog.close());
  dialog.addEventListener('click', event => {
    if (event.target === dialog) dialog.close();
  });
  window.addEventListener('hashchange', () => dialog.close());
}

function setupCopy() {
  for (const block of document.querySelectorAll('.commands')) {
    // ガイドのコードを唯一のコピー元にする。想定外の書式なら元の表示を保つ。
    const code = block.querySelector('pre code');
    if (!code) continue;
    const lines = code.textContent.trimEnd().split('\n');
    if (lines.length !== 2 || lines.some(line => !line.trim())) continue;
    const commands = document.createElement('div');
    const message = document.createElement('div');
    message.className = 'feedback';
    message.setAttribute('role', 'status');
    lines.forEach((line, i) => {
      const row = document.createElement('div');
      row.className = 'command-line';
      const text = document.createElement('code');
      text.textContent = line;
      const button = document.querySelector('#copy-action').content.firstElementChild.cloneNode(true);
      const label = i === 0 ? '導入' : '起動';
      button.setAttribute('aria-label', label + 'コマンドをコピー');
      button.addEventListener('click', async () => {
        try {
          await navigator.clipboard.writeText(line);
          message.textContent = label + 'コマンドをコピーしました。';
        } catch {
          const range = document.createRange();
          range.selectNodeContents(text);
          const selection = window.getSelection();
          selection.removeAllRanges();
          selection.addRange(range);
          message.textContent = '自動でコピーできませんでした。選択したコマンドを手動でコピーしてください。';
        }
      });
      row.append(text, button);
      commands.append(row);
    });
    commands.append(message);
    const source = code.closest('.highlighter-rouge') || code.closest('pre');
    source.replaceWith(commands);
  }
}

setupMenu();
if (document.getElementById('demo')) {
  setupGPU();
  setupAgents();
  setupRouting();
  setupScreens();
  setupCopy();
  setupLinks();
}
