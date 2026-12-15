<#
.SYNOPSIS
    Shows the history of Build.ps1 and Test.ps1 runs as a local web page.
.DESCRIPTION
    Reads Saved\RunHistory\runs.jsonl and writes a self-contained page (no internet needed)
    to Saved\RunHistory\history.html, then opens it in the default browser.
.EXAMPLE
    .\Scripts\Show-History.ps1
    .\Scripts\Show-History.ps1 -NoOpen
#>
[CmdletBinding()]
param([switch]$NoOpen)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Dir      = Join-Path $RepoRoot "Saved\RunHistory"
$Jsonl    = Join-Path $Dir "runs.jsonl"
$Out      = Join-Path $Dir "history.html"

$lines = @()
if (Test-Path $Jsonl) {
    $lines = @(Get-Content -Encoding UTF8 $Jsonl | Where-Object { $_.Trim() -ne "" })
}
# Each line is already JSON; join them into an array. Escape "</" so data can't end the script tag.
$data = ("[" + ($lines -join ",") + "]").Replace("</", "<\/")

$html = @'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>AigenticARPG run history</title>
<style>
  :root { --bg:#f6f7f9; --card:#fff; --text:#1d2330; --muted:#667085; --line:#e4e7ec;
          --pass:#1a7f4b; --passbg:#e3f5ea; --fail:#c0352b; --failbg:#fbe6e4; --build:#4b6bdc; --test:#8b5cc7; }
  * { box-sizing:border-box; }
  body { margin:0; font:14px/1.45 "Segoe UI", system-ui, sans-serif; background:var(--bg); color:var(--text); }
  main { max-width:1200px; margin:0 auto; padding:24px; }
  h1 { font-size:20px; margin:0 0 4px; }
  .sub { color:var(--muted); margin-bottom:20px; }
  .cards { display:grid; grid-template-columns:repeat(auto-fit,minmax(200px,1fr)); gap:12px; margin-bottom:20px; }
  .card { background:var(--card); border:1px solid var(--line); border-radius:8px; padding:14px 16px; }
  .card .k { color:var(--muted); font-size:12px; text-transform:uppercase; letter-spacing:.04em; }
  .card .v { font-size:22px; font-weight:600; margin-top:4px; }
  .card .s { color:var(--muted); font-size:12px; margin-top:2px; }
  .panel { background:var(--card); border:1px solid var(--line); border-radius:8px; padding:14px 16px; margin-bottom:20px; }
  .panel h2 { font-size:14px; margin:0 0 10px; }
  .legend { color:var(--muted); font-size:12px; margin-top:6px; }
  .legend span { display:inline-block; width:10px; height:10px; border-radius:2px; margin:0 4px 0 12px; vertical-align:-1px; }
  .filters { display:flex; gap:12px; align-items:center; margin-bottom:10px; }
  select { font:inherit; padding:4px 8px; border:1px solid var(--line); border-radius:6px; background:#fff; }
  table { width:100%; border-collapse:collapse; background:var(--card); border:1px solid var(--line); border-radius:8px; overflow:hidden; }
  th, td { text-align:left; padding:8px 10px; border-bottom:1px solid var(--line); vertical-align:top; }
  th { background:#fafbfc; font-size:12px; color:var(--muted); text-transform:uppercase; letter-spacing:.04em; }
  tr:last-child td { border-bottom:none; }
  .pill { display:inline-block; padding:1px 8px; border-radius:999px; font-size:12px; font-weight:600; }
  .pass { color:var(--pass); background:var(--passbg); }
  .fail { color:var(--fail); background:var(--failbg); }
  .type { font-weight:600; }
  .type.build { color:var(--build); } .type.test { color:var(--test); }
  .mono { font-family:Consolas, monospace; font-size:12px; }
  .muted { color:var(--muted); }
  .num { text-align:right; white-space:nowrap; }
  .empty { padding:40px; text-align:center; color:var(--muted); }
</style>
</head>
<body>
<main>
  <h1>AigenticARPG run history</h1>
  <div class="sub" id="sub"></div>
  <div class="cards" id="cards"></div>
  <div class="panel">
    <h2>Duration of recent runs (seconds)</h2>
    <svg id="trend" width="100%" height="140" role="img" aria-label="Duration of recent runs"></svg>
    <div class="legend"><span style="background:var(--pass)"></span>pass<span style="background:var(--fail)"></span>fail
      &nbsp;&nbsp;Oldest on the left. Hover a bar for details.</div>
  </div>
  <div class="filters">
    <label>Type <select id="fType"><option value="">All</option><option value="build">Build</option><option value="test">Test</option></select></label>
    <label>Result <select id="fResult"><option value="">All</option><option value="pass">Pass</option><option value="fail">Fail</option></select></label>
    <span class="muted" id="count"></span>
  </div>
  <table>
    <thead><tr><th>Time</th><th>Type</th><th>Result</th><th class="num">Duration</th><th>Commit</th><th>Details</th></tr></thead>
    <tbody id="rows"></tbody>
  </table>
</main>
<script id="data" type="application/json">__DATA__</script>
<script>
const runs = JSON.parse(document.getElementById('data').textContent)
  .sort((a, b) => new Date(b.timestamp) - new Date(a.timestamp));

function el(tag, attrs, ...kids) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs || {})) e.setAttribute(k, v);
  for (const c of kids) if (c != null) e.append(c);
  return e;
}
const fmtTime = t => new Date(t).toLocaleString([], { year:'numeric', month:'short', day:'numeric', hour:'2-digit', minute:'2-digit', second:'2-digit' });
const fmtDur = s => s >= 60 ? `${Math.floor(s / 60)}m ${Math.round(s % 60)}s` : `${(+s).toFixed(1)}s`;
const ago = t => { const m = Math.round((Date.now() - new Date(t)) / 60000);
  return m < 1 ? 'just now' : m < 60 ? `${m} min ago` : m < 1440 ? `${Math.round(m / 60)} h ago` : `${Math.round(m / 1440)} d ago`; };

document.getElementById('sub').textContent = runs.length
  ? `${runs.length} runs recorded. Page generated ${fmtTime(new Date())}.`
  : 'No runs recorded yet. Run .\\Scripts\\Build.ps1 or .\\Scripts\\Test.ps1, then generate this page again.';

function card(k, v, s, cls) {
  return el('div', { class: 'card' }, el('div', { class: 'k' }, k), el('div', { class: 'v', style: cls ? `color:var(--${cls})` : '' }, v), el('div', { class: 's' }, s || ''));
}
const cards = document.getElementById('cards');
for (const type of ['build', 'test']) {
  const list = runs.filter(r => r.type === type);
  const last = list[0];
  const name = type === 'build' ? 'Build' : 'Test';
  if (!last) { cards.append(card(`Last ${name.toLowerCase()}`, '-', 'none yet')); continue; }
  const label = last.result === 'pass' ? 'Passed' : 'Failed';
  cards.append(card(`Last ${name.toLowerCase()}`, label, `${ago(last.timestamp)} \u00b7 ${fmtDur(last.duration)}`, last.result));
  const ok = list.filter(r => r.result === 'pass').length;
  cards.append(card(`${name} pass rate`, `${Math.round(100 * ok / list.length)}%`, `${ok} of ${list.length} runs`));
}

// Duration trend: last 40 runs, one bar each, colored by result, outlined by type.
(function drawTrend() {
  const svg = document.getElementById('trend');
  const recent = runs.slice(0, 40).reverse();
  if (!recent.length) return;
  const W = svg.clientWidth || 1000, H = 140, pad = { l: 36, r: 6, t: 8, b: 18 };
  const max = Math.max(...recent.map(r => r.duration), 1);
  const bw = Math.min(40, (W - pad.l - pad.r) / recent.length);
  const ns = 'http://www.w3.org/2000/svg';
  const add = (tag, a, text) => { const e = document.createElementNS(ns, tag);
    for (const [k, v] of Object.entries(a)) e.setAttribute(k, v); if (text != null) e.textContent = text; svg.append(e); return e; };
  for (const f of [0, 0.5, 1]) {
    const y = pad.t + (H - pad.t - pad.b) * (1 - f);
    add('line', { x1: pad.l, x2: W - pad.r, y1: y, y2: y, stroke: '#e4e7ec' });
    add('text', { x: pad.l - 6, y: y + 4, 'text-anchor': 'end', 'font-size': 11, fill: '#667085' }, Math.round(max * f));
  }
  recent.forEach((r, i) => {
    const h = Math.max(2, (H - pad.t - pad.b) * r.duration / max);
    const rect = add('rect', { x: pad.l + i * bw + 1, y: H - pad.b - h, width: Math.max(2, bw - 2), height: h, rx: 2,
      fill: r.result === 'pass' ? '#1a7f4b' : '#c0352b', opacity: r.type === 'build' ? 0.55 : 0.95 });
    const t = document.createElementNS(ns, 'title');
    t.textContent = `${r.type} ${r.result} \u00b7 ${fmtDur(r.duration)} \u00b7 ${fmtTime(r.timestamp)}`;
    rect.append(t);
  });
  add('text', { x: pad.l, y: H - 3, 'font-size': 11, fill: '#667085' }, 'Lighter bars: builds \u00b7 darker bars: tests');
})();

function details(r) {
  const d = r.details || {};
  const box = el('div');
  if (r.type === 'build') {
    box.append(el('div', null, `${d.target || ''} ${d.platform || ''} ${d.config || ''}`.trim()));
    if (d.errors || d.warnings) box.append(el('div', { class: 'muted' }, `${d.errors || 0} errors, ${d.warnings || 0} warnings`));
  } else {
    box.append(el('div', null, `Filter ${d.filter || ''}: ${d.passed || 0}/${d.total || 0} passed` + (d.failed ? `, ${d.failed} failed` : '') + (d.notRun ? `, ${d.notRun} not run` : '')));
    for (const f of (d.failedTests || [])) box.append(el('div', { class: 'mono', style: 'color:var(--fail)' }, f));
  }
  if (r.note) box.append(el('div', { class: 'muted' }, r.note));
  if (r.log) box.append(el('div', { class: 'mono muted' }, r.log));
  return box;
}

function render() {
  const ft = document.getElementById('fType').value, fr = document.getElementById('fResult').value;
  const list = runs.filter(r => (!ft || r.type === ft) && (!fr || r.result === fr));
  const body = document.getElementById('rows');
  body.replaceChildren();
  document.getElementById('count').textContent = `${list.length} of ${runs.length} runs`;
  if (!list.length) { body.append(el('tr', null, el('td', { colspan: 6, class: 'empty' }, 'No runs match.'))); return; }
  for (const r of list) {
    const commit = el('span', { class: 'mono' }, (r.commit || '?') + (r.dirty ? '*' : ''));
    body.append(el('tr', null,
      el('td', null, fmtTime(r.timestamp)),
      el('td', null, el('span', { class: 'type ' + r.type }, r.type === 'build' ? 'Build' : 'Test')),
      el('td', null, el('span', { class: 'pill ' + r.result }, r.result === 'pass' ? 'Pass' : 'Fail')),
      el('td', { class: 'num' }, fmtDur(r.duration)),
      el('td', { title: r.dirty ? 'Uncommitted changes were present' : '' }, commit, el('div', { class: 'muted' }, r.branch || '')),
      el('td', null, details(r))));
  }
}
document.getElementById('fType').onchange = render;
document.getElementById('fResult').onchange = render;
render();
</script>
</body>
</html>
'@

New-Item -ItemType Directory -Force -Path $Dir | Out-Null
$html = $html.Replace("__DATA__", $data)
[IO.File]::WriteAllText($Out, $html, (New-Object Text.UTF8Encoding($false)))
Write-Host "Run history: $($lines.Count) runs -> $Out"
if (-not $NoOpen) { Start-Process $Out }
