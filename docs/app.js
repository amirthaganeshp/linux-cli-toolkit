const t=document.getElementById('themeToggle');if(t)t.addEventListener('click',()=>{const c=document.documentElement.getAttribute('data-theme')==='light'?'dark':'light';document.documentElement.setAttribute('data-theme',c);try{localStorage.setItem('theme',c);}catch(e){}});

const CMDS = [
  { fam: 'Files', cmd: 'ls -lhA', use: 'List all files including hidden with human sizes' },
  { fam: 'Files', cmd: 'mkdir -p a/b/c', use: 'Create nested directories idempotently without errors' },
  { fam: 'Files', cmd: 'cp -a src/ dst/', use: 'Archive copy preserving permissions, timestamps & symlinks' },
  { fam: 'Files', cmd: 'find . -type f -name "*.log" -print0', use: 'Null-safe recursive search for filenames with spaces' },
  { fam: 'Text', cmd: 'grep -rnE "ERR|500" logs/', use: 'Recursive extended-regex search with line numbers' },
  { fam: 'Text', cmd: "awk -F',' '{sum+=$3} END{print sum}'", use: 'Columnar streaming field sum in a single pass' },
  { fam: 'Text', cmd: "sed -E 's/http:/https:/g'", use: 'Stream find/replace cleanly across pipes or files' },
  { fam: 'System', cmd: 'tar -czf backup.tar.gz app/', use: 'Compress directory archive with gzip' },
  { fam: 'System', cmd: 'ss -tulpn', use: 'Inspect listening TCP/UDP sockets & owning PIDs' },
  { fam: 'System', cmd: 'df -h && free -m', use: 'Check filesystem disk usage and RAM pressure' },
];
let cmdFam = 'All';
document.getElementById('cmdTabs').innerHTML = ['All', 'Files', 'Text', 'System'].map((f) => `<button type="button" class="seg-btn ${f==='All'?'active':''}" data-f="${f}">${f}</button>`).join('');
document.getElementById('cmdTabs').querySelectorAll('.seg-btn').forEach((b) => b.addEventListener('click', () => { cmdFam = b.dataset.f; renderCmds(); }));

function renderCmds() {
  document.getElementById('cmdTabs').querySelectorAll('.seg-btn').forEach((b) => b.classList.toggle('active', b.dataset.f === cmdFam));
  const list = cmdFam === 'All' ? CMDS : CMDS.filter((c) => c.fam === cmdFam);
  document.getElementById('cmdGrid').innerHTML = list.map((c) => `<div class="card"><strong>${c.fam}</strong><code>${c.cmd}</code><span>${c.use}</span></div>`).join('');
}

// chmod calculator
const PERMS = [{ role: 'Owner (u)', r: true, w: true, x: true }, { role: 'Group (g)', r: true, w: false, x: true }, { role: 'Other (o)', r: true, w: false, x: false }];
function renderPerms() {
  document.getElementById('permGrid').innerHTML = PERMS.map((p, i) => `
    <div class="perm-col">
      <strong>${p.role}</strong>
      <label><input type="checkbox" data-i="${i}" data-k="r" ${p.r ? 'checked' : ''}> Read (4)</label>
      <label><input type="checkbox" data-i="${i}" data-k="w" ${p.w ? 'checked' : ''}> Write (2)</label>
      <label><input type="checkbox" data-i="${i}" data-k="x" ${p.x ? 'checked' : ''}> Exec (1)</label>
    </div>
  `).join('');
  document.getElementById('permGrid').querySelectorAll('input').forEach((cb) => cb.addEventListener('change', (e) => {
    PERMS[Number(e.target.dataset.i)][e.target.dataset.k] = e.target.checked;
    renderPerms();
  }));
  const octal = PERMS.map((p) => (p.r ? 4 : 0) + (p.w ? 2 : 0) + (p.x ? 1 : 0)).join('');
  const sym = '-' + PERMS.map((p) => (p.r ? 'r' : '-') + (p.w ? 'w' : '-') + (p.x ? 'x' : '-')).join('');
  document.getElementById('permOut').textContent = `$ chmod 0${octal} deploy.sh\nSymbolic: ${sym}  |  Octal: 0${octal}`;
}

const LOGS = [
  '2023-03-01 GET /api/orders 200 14ms',
  '2023-03-01 POST /api/pay 500 220ms',
  '2023-03-01 GET /health 200 3ms',
  '2023-03-01 GET /api/users 404 9ms',
  '2023-03-01 POST /api/pay 500 198ms',
  '2023-03-01 GET /api/items 200 18ms',
];
function renderGrep() {
  const pat = document.getElementById('grepPat').value.trim();
  const hits = LOGS.filter((l) => !pat || l.includes(pat));
  const counts = {};
  hits.forEach((l) => { const ep = l.split(' ')[2]; counts[ep] = (counts[ep] || 0) + 1; });
  const awkOut = Object.entries(counts).map(([ep, c]) => `${c} ${ep}`).join('\n') || '(0 matches)';
  document.getElementById('grepOut').textContent = `$ grep "${pat}" access.log | awk '{cnt[$3]++} END{for(k in cnt) print cnt[k], k}'\n\n--- Matched Lines (${hits.length}) ---\n${hits.join('\n') || '(none)'}\n\n--- awk Endpoint Summary ---\n${awkOut}`;
}
document.getElementById('grepPat').addEventListener('input', renderGrep);
document.getElementById('btnAllLogs').addEventListener('click', () => { document.getElementById('grepPat').value = ''; renderGrep(); });

const MODS = [
  ['00_linux_commands_basics', 'README cheat sheet + cli_basics_walkthrough.sh in demo_sandbox/'],
  ['01_filesystem_and_permissions', 'safe_backup.sh (tar retention) & audit_perms.sh (find -print0)'],
  ['02_text_processing_awk_sed_jq', 'log_summary.sh & csv_to_ndjson.sh'],
  ['03_processes_signals_and_cron', 'retry_cmd.sh (backoff) & lock_run.sh (atomic mkdir lock)'],
  ['04_networking_and_ssh', 'check_ports.sh & ssh_tunnel_helper.sh'],
  ['05_system_diagnostics', 'sys_snapshot.sh disk/memory threshold snapshot'],
];
document.getElementById('modGrid').innerHTML = MODS.map(([m, d]) => `<div class="card"><strong>${m}</strong><span>${d}</span></div>`).join('');

renderCmds();
renderPerms();
renderGrep();
