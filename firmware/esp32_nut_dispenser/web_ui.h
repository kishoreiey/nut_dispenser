#pragma once
#include <Arduino.h>

const char INDEX_HTML[] PROGMEM = R"rawliteral(
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Nut Dispenser</title>
<style>
  :root { --bg:#0f172a; --card:#1e293b; --fg:#f8fafc; --muted:#94a3b8; --pri:#f59e0b; --pri-fg:#111827; --bd:#334155; }
  * { box-sizing:border-box; font-family:system-ui,-apple-system,sans-serif; }
  body { margin:0; padding:16px; background:var(--bg); color:var(--fg); display:flex; justify-content:center; }
  .wrap { width:100%; max-width:440px; display:flex; flex-direction:column; gap:14px; }
  .card { background:var(--card); border:1px solid var(--bd); border-radius:16px; padding:16px; }
  h1 { margin:0 0 4px; font-size:20px; }
  h2 { margin:0 0 10px; font-size:15px; color:var(--muted); text-transform:uppercase; letter-spacing:.04em; }
  .sub { font-size:13px; color:var(--muted); }
  .row { display:flex; gap:10px; }
  button {
    flex:1; padding:14px 12px; border-radius:12px; border:1px solid var(--bd);
    background:#334155; color:var(--fg); font-size:15px; font-weight:600; cursor:pointer;
  }
  button:active { transform:scale(0.98); }
  .pri { background:var(--pri); color:var(--pri-fg); border-color:var(--pri); }
  .sm { padding:10px; font-size:13px; }
  label { display:block; font-size:13px; color:var(--muted); margin:8px 0 4px; }
  input[type=number], input[type=time] {
    width:100%; padding:10px; border-radius:10px; border:1px solid var(--bd);
    background:#0f172a; color:var(--fg); font-size:15px;
  }
  .toggle { display:flex; align-items:center; justify-content:space-between; margin:6px 0 10px; }
  .badge { display:inline-block; padding:4px 10px; border-radius:99px; font-size:12px; background:#0f172a; border:1px solid var(--bd); color:var(--muted); }
  #msg { font-size:13px; color:#38bdf8; min-height:18px; margin-top:8px; }
</style>
</head>
<body>
<div class="wrap">
  <div class="card">
    <h1>Nescaf&eacute; Nut Dispenser</h1>
    <div class="sub">http://nutdispenser.local &middot; <span id="clock">Loading...</span></div>
    <div style="margin-top:8px"><span class="badge" id="last">Last: --</span></div>
  </div>

  <div class="card">
    <h2>Manual Control</h2>
    <div class="row">
      <button class="pri" onclick="act('/api/dispense?n=1','Dispensing 1 batch...')">Dispense 1&times;</button>
      <button onclick="act('/api/dispense?n=2','Dispensing 2 batches...')">Dispense 2&times;</button>
    </div>
    <div class="row" style="margin-top:10px">
      <button class="sm" onclick="act('/api/nudge?dir=b','Nudging backward...')">&larr; Nudge Back</button>
      <button class="sm" onclick="act('/api/nudge?dir=u','Running unjam wiggle...')">Unjam Shake</button>
      <button class="sm" onclick="act('/api/nudge?dir=f','Nudging forward...')">Nudge Fwd &rarr;</button>
    </div>
    <div id="msg"></div>
  </div>

  <div class="card">
    <h2>Daily Soak Schedule</h2>
    <div class="toggle">
      <span style="font-size:14px">Auto-dispense once daily</span>
      <input id="schedEn" type="checkbox" style="width:20px;height:20px">
    </div>
    <label for="schedTime">Daily Time (Local)</label>
    <input id="schedTime" type="time" value="21:00">

    <label for="spinMs" style="margin-top:12px">360&deg; Spin Duration (ms) &mdash; Tune 1 Full Turn</label>
    <input id="spinMs" type="number" min="200" max="5000" step="25" value="1500">

    <button class="pri" style="width:100%;margin-top:12px" onclick="saveCfg()">Save Settings</button>
  </div>
</div>

<script>
async function refresh() {
  try {
    const r = await fetch('/api/status');
    const d = await r.json();
    document.getElementById('clock').textContent = d.time;
    document.getElementById('last').textContent = 'Last: ' + d.last;
    if (document.activeElement.tagName !== 'INPUT') {
      document.getElementById('schedEn').checked = d.schedEn;
      document.getElementById('schedTime').value =
        String(d.schedH).padStart(2,'0') + ':' + String(d.schedM).padStart(2,'0');
      document.getElementById('spinMs').value = d.spinMs;
    }
  } catch (e) {}
}
async function act(url, label) {
  document.getElementById('msg').textContent = label;
  try {
    const r = await fetch(url, { method: 'POST' });
    document.getElementById('msg').textContent = await r.text();
    refresh();
  } catch (e) {
    document.getElementById('msg').textContent = 'Request failed';
  }
}
async function saveCfg() {
  const en = document.getElementById('schedEn').checked ? 1 : 0;
  const [h, m] = document.getElementById('schedTime').value.split(':');
  const ms = document.getElementById('spinMs').value;
  await act(`/api/config?en=${en}&h=${h}&m=${m}&ms=${ms}`, 'Saving...');
}
refresh();
setInterval(refresh, 5000);
</script>
</body>
</html>
)rawliteral";
