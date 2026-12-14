const t=document.getElementById('themeToggle');if(t)t.addEventListener('click',()=>{const c=document.documentElement.getAttribute('data-theme')==='light'?'dark':'light';document.documentElement.setAttribute('data-theme',c);try{localStorage.setItem('theme',c);}catch(e){}});

const CMDS = [
  { fam: 'Navigation', cmd: 'pwd', use: 'Print current working directory path' },
  { fam: 'Navigation', cmd: 'cd /var/log && cd -', use: 'Change directory; cd - jumps back to previous dir' },
  { fam: 'Navigation', cmd: 'ls -lhA', use: 'List all files including hidden (.env) with human sizes' },
  { fam: 'Navigation', cmd: 'tree -L 2', use: 'Visual directory hierarchy up to 2 levels deep' },
  { fam: 'Navigation', cmd: 'cat / less file.log', use: 'Print file or page interactively without loading RAM' },
  { fam: 'Navigation', cmd: 'head -n 20 / tail -f app.log', use: 'Inspect first 20 lines or stream live appended logs' },
  { fam: 'Navigation', cmd: 'wc -l *.csv', use: 'Count lines (-l), words (-w), or bytes (-c)' },
  { fam: 'Files', cmd: 'mkdir -p a/b/c', use: 'Create nested parent directories without errors' },
  { fam: 'Files', cmd: 'touch notes.txt', use: 'Create empty file or refresh modification timestamp' },
  { fam: 'Files', cmd: 'cp -a src/ dst/', use: 'Recursive archive copy preserving perms & symlinks' },
  { fam: 'Files', cmd: 'mv old.txt archive/', use: 'Move or rename file/directory atomically' },
  { fam: 'Files', cmd: 'rm -rf temp_dir/', use: 'Recursively remove files/dirs (double check path!)' },
  { fam: 'Files', cmd: 'ln -s /opt/app/current /app/live', use: 'Create symbolic link pointing to target path' },
  { fam: 'Text', cmd: 'grep -rnE "ERR|500" logs/', use: 'Recursive regex search with filenames & line numbers' },
  { fam: 'Text', cmd: 'find . -type f -name "*.log" -print0', use: 'Search by name/size/mtime safe for spaces via xargs -0' },
  { fam: 'Text', cmd: "awk -F',' '{sum+=$3} END{print sum}'", use: 'Stream column extraction and field aggregation' },
  { fam: 'Text', cmd: "sed -i.bak 's/http:/https:/g' cfg", use: 'In-place stream regex substitution with backup' },
  { fam: 'Text', cmd: 'cut -d"," -f1,3 | sort | uniq -c', use: 'Slice CSV columns, sort, and frequency-count' },
  { fam: 'Text', cmd: 'jq ".items[] | {id, status}" data.json', use: 'Filter and reshape JSON payloads on CLI' },
  { fam: 'Text', cmd: 'diff -u old.conf new.conf', use: 'Unified line-by-line diff between two files' },
  { fam: 'Perms', cmd: 'chmod 0750 deploy.sh', use: 'Set rwxr-x--- permissions cleanly using octal bits' },
  { fam: 'Perms', cmd: 'chown -R appuser:appgrp /srv/app', use: 'Change file owner and group recursively' },
  { fam: 'Perms', cmd: 'id && whoami', use: 'Inspect current username, UID/GID & sudo groups' },
  { fam: 'Process', cmd: 'ps aux | grep python', use: 'List running processes with CPU/MEM/PID details' },
  { fam: 'Process', cmd: 'top / htop', use: 'Live interactive CPU, memory, and load monitor' },
  { fam: 'Process', cmd: 'kill -TERM <pid> / kill -9 <pid>', use: 'Graceful shutdown (15) or force kill (9) a process' },
  { fam: 'Network', cmd: 'ss -tulpn', use: 'List listening TCP/UDP ports & owning processes' },
  { fam: 'Network', cmd: 'curl -sS -i https://api/health', use: 'Send HTTP request showing status headers cleanly' },
  { fam: 'Network', cmd: 'ssh -L 5432:db:5432 bastion', use: 'Open secure SSH local port-forwarding tunnel' },
  { fam: 'Network', cmd: 'scp -r dist/ user@host:/var/www/', use: 'Copy files securely over SSH' },
  { fam: 'Disk', cmd: 'tar -czf backup.tar.gz app/', use: 'Archive & gzip directory (-xzf to extract)' },
  { fam: 'Disk', cmd: 'df -h && du -sh *', use: 'Check free filesystem space & per-folder disk usage' },
];
let cmdFam = 'All';
document.getElementById('cmdTabs').innerHTML = ['All', 'Navigation', 'Files', 'Text', 'Perms', 'Process', 'Network', 'Disk'].map((f) => `<button type="button" class="seg-btn ${f==='All'?'active':''}" data-f="${f}">${f}</button>`).join('');
document.getElementById('cmdTabs').querySelectorAll('.seg-btn').forEach((b) => b.addEventListener('click', () => { cmdFam = b.dataset.f; renderCmds(); }));
document.getElementById('cmdSearch').addEventListener('input', renderCmds);

function renderCmds() {
  document.getElementById('cmdTabs').querySelectorAll('.seg-btn').forEach((b) => b.classList.toggle('active', b.dataset.f === cmdFam));
  const q = document.getElementById('cmdSearch').value.trim().toLowerCase();
  const list = CMDS.filter((c) => (cmdFam === 'All' || c.fam === cmdFam) && (!q || c.cmd.toLowerCase().includes(q) || c.use.toLowerCase().includes(q)));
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

const REPO = 'https://github.com/amirthaganeshp/linux-cli-toolkit/tree/main';
const MODS = [
  ['00_linux_commands_basics', 'README cheat sheet + cli_basics_walkthrough.sh in demo_sandbox/'],
  ['01_filesystem_and_permissions', 'safe_backup.sh (tar retention) & audit_perms.sh (find -print0)'],
  ['02_text_processing_awk_sed_jq', 'log_summary.sh & csv_to_ndjson.sh'],
  ['03_processes_signals_and_cron', 'retry_cmd.sh (backoff) & lock_run.sh (atomic mkdir lock)'],
  ['04_networking_and_ssh', 'check_ports.sh & ssh_tunnel_helper.sh'],
  ['05_system_diagnostics', 'sys_snapshot.sh disk/memory threshold snapshot'],
];
document.getElementById('modGrid').innerHTML = MODS.map(([m, d]) => `<a class="card" href="${REPO}/${m}" target="_blank" rel="noopener"><strong>${m} ↗</strong><span>${d}</span></a>`).join('');

renderCmds();
renderPerms();
renderGrep();
