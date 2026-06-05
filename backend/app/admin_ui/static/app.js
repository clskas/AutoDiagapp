const TOKEN_KEY = 'autodiag_admin_token';

function getToken() {
  return localStorage.getItem(TOKEN_KEY);
}

function setToken(t) {
  if (t) localStorage.setItem(TOKEN_KEY, t);
  else localStorage.removeItem(TOKEN_KEY);
}

async function api(path, options = {}) {
  const headers = { ...(options.headers || {}) };
  const token = getToken();
  if (token) headers['Authorization'] = `Bearer ${token}`;
  if (options.body && !headers['Content-Type']) {
    headers['Content-Type'] = 'application/json';
  }
  const res = await fetch(path, { ...options, headers });
  if (res.status === 401 || res.status === 403) {
    setToken(null);
    showLogin('Session expirée ou accès refusé');
    throw new Error('auth');
  }
  if (!res.ok) {
    const err = await res.text();
    throw new Error(err || res.statusText);
  }
  const ct = res.headers.get('content-type') || '';
  if (ct.includes('application/json')) return res.json();
  return res.text();
}

function showLogin(msg) {
  document.getElementById('login-view').classList.remove('hidden');
  document.getElementById('app-view').classList.add('hidden');
  const el = document.getElementById('login-error');
  if (msg) { el.textContent = msg; el.classList.remove('hidden'); }
  else el.classList.add('hidden');
}

function showApp() {
  document.getElementById('login-view').classList.add('hidden');
  document.getElementById('app-view').classList.remove('hidden');
}

async function login(email, password) {
  const body = new URLSearchParams({ username: email, password });
  const res = await fetch('/api/v1/auth/login', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body,
  });
  if (!res.ok) {
    const d = await res.json().catch(() => ({}));
    throw new Error(d.detail || 'Identifiants incorrects');
  }
  const data = await res.json();
  setToken(data.access_token);
  const me = await api('/api/v1/auth/me');
  if (me.role !== 'admin') {
    setToken(null);
    throw new Error('Ce compte n\'est pas administrateur');
  }
  document.getElementById('admin-email').textContent = me.email;
  return me;
}

function switchSection(name) {
  document.querySelectorAll('main > section').forEach(s => s.classList.add('hidden'));
  document.getElementById('sec-' + name).classList.remove('hidden');
  document.querySelectorAll('.nav-btn').forEach(b => {
    b.classList.toggle('active', b.dataset.section === name);
  });
  loadSection(name);
}

async function loadSection(name) {
  try {
    if (name === 'dashboard') await loadDashboard();
    else if (name === 'users') await loadUsers();
    else if (name === 'fleets') await loadFleets();
    else if (name === 'alerts') await loadAlerts();
    else if (name === 'subscriptions') await loadSubscriptions();
    else if (name === 'feedback') await loadFeedback();
    else if (name === 'system') await loadSystem();
  } catch (e) {
    if (e.message !== 'auth') console.error(e);
  }
}

async function loadDashboard() {
  const kpi = await api('/admin/dashboard');
  const grid = document.getElementById('kpi-grid');
  const items = [
    ['Utilisateurs', kpi.user_count],
    ['Flottes', kpi.fleet_count],
    ['Véhicules', kpi.vehicle_count],
    ['Alertes aujourd\'hui', kpi.alerts_today],
    ['Diagnostics', kpi.diagnostics_count],
  ];
  grid.innerHTML = items.map(([l, v]) =>
    `<div class="bg-white rounded-lg p-4 shadow"><div class="text-2xl font-bold text-emerald-700">${v}</div><div class="text-xs text-slate-500">${l}</div></div>`
  ).join('');

  const stats = await api('/admin/diagnostics/stats?days=30');
  const chart = document.getElementById('diag-chart');
  if (!stats.length) {
    chart.textContent = 'Aucune donnée diagnostic.';
    return;
  }
  const max = Math.max(...stats.map(s => s.count), 1);
  chart.innerHTML = stats.map(s => {
    const h = Math.round((s.count / max) * 80);
    return `<div class="inline-flex flex-col items-center mx-1" title="${s.date}: ${s.count}">
      <div class="bg-emerald-500 w-4 rounded-t" style="height:${h}px"></div>
      <span class="text-[9px] text-slate-400 mt-1">${s.date.slice(5)}</span>
    </div>`;
  }).join('');
}

async function loadUsers() {
  const users = await api('/admin/users?limit=100');
  const tbody = document.getElementById('users-tbody');
  tbody.innerHTML = users.map(u => {
    const created = u.created_at ? new Date(u.created_at).toLocaleDateString('fr-FR') : '—';
    return `<tr class="border-t">
      <td class="p-2">${u.id}</td>
      <td class="p-2">${u.email}</td>
      <td class="p-2 text-center"><select data-uid="${u.id}" class="role-sel border rounded text-xs">${['driver','mechanic','fleet','admin'].map(r =>
        `<option value="${r}" ${r===u.role?'selected':''}>${r}</option>`).join('')}</select></td>
      <td class="p-2 text-center"><input type="checkbox" data-uid="${u.id}" class="active-chk" ${u.is_active?'checked':''} /></td>
      <td class="p-2">${created}</td>
      <td class="p-2"><button class="save-user text-emerald-700 text-xs underline" data-uid="${u.id}">Enregistrer</button></td>
    </tr>`;
  }).join('');

  tbody.querySelectorAll('.save-user').forEach(btn => {
    btn.addEventListener('click', async () => {
      const id = btn.dataset.uid;
      const role = tbody.querySelector(`.role-sel[data-uid="${id}"]`).value;
      const is_active = tbody.querySelector(`.active-chk[data-uid="${id}"]`).checked;
      await api(`/admin/users/${id}`, { method: 'PATCH', body: JSON.stringify({ role, is_active }) });
      btn.textContent = 'OK ✓';
      setTimeout(() => { btn.textContent = 'Enregistrer'; }, 1500);
    });
  });
}

async function loadFleets() {
  const fleets = await api('/admin/fleets');
  const el = document.getElementById('fleets-list');
  if (!fleets.length) { el.innerHTML = '<p class="text-slate-500">Aucune flotte.</p>'; return; }
  el.innerHTML = fleets.map(f => `
    <div class="bg-white rounded-lg p-4 shadow">
      <div class="font-semibold">${f.name}</div>
      <div class="text-sm text-slate-600">Manager : ${f.manager_email || '—'}</div>
      <div class="text-sm">Véhicules : ${f.vehicle_count} / ${f.max_vehicles} · Alertes actives : ${f.active_alerts}</div>
    </div>`).join('');
}

async function loadAlerts() {
  const alerts = await api('/admin/alerts?limit=50');
  const el = document.getElementById('alerts-list');
  if (!alerts.length) { el.innerHTML = '<p class="text-slate-500">Aucune alerte.</p>'; return; }
  el.innerHTML = alerts.map(a => {
    const sev = a.severity === 'r' ? 'sev-r' : a.severity === 'o' ? 'sev-o' : 'sev-g';
    const dt = new Date(a.created_at).toLocaleString('fr-FR');
    return `<div class="bg-white rounded p-3 shadow text-sm">
      <span class="${sev} font-bold">[${a.severity}]</span> ${a.title}
      <span class="text-slate-400 ml-2">${dt}</span>
      <div class="text-slate-600 text-xs">${a.body || ''}</div>
    </div>`;
  }).join('');
}

async function loadSubscriptions() {
  const subs = await api('/admin/subscriptions');
  const tbody = document.getElementById('subs-tbody');
  if (!subs.length) { tbody.innerHTML = '<tr><td colspan="4" class="p-4 text-slate-500">Aucun abonnement enregistré.</td></tr>'; return; }
  tbody.innerHTML = subs.map(s => {
    const exp = s.expires_at ? new Date(s.expires_at).toLocaleDateString('fr-FR') : '—';
    return `<tr class="border-t"><td class="p-2">${s.user_email}</td><td class="p-2 text-center">${s.plan_id}</td>
      <td class="p-2 text-center">${s.status}</td><td class="p-2">${exp}</td></tr>`;
  }).join('');
}

async function loadFeedback() {
  const items = await api('/admin/ml/feedback?limit=50');
  const el = document.getElementById('feedback-list');
  if (!items.length) { el.innerHTML = '<p class="text-slate-500">Aucun feedback.</p>'; return; }
  el.innerHTML = items.map(f => {
    const ok = f.was_correct ? '✓ Correct' : '✗ Incorrect';
    const dt = new Date(f.created_at).toLocaleString('fr-FR');
    return `<div class="bg-white rounded p-3 shadow text-sm">${ok} — véh. #${f.vehicle_id} — ${dt}
      <div class="text-xs text-slate-500">${f.notes || ''}</div></div>`;
  }).join('');
}

async function loadSystem() {
  const info = await api('/admin/system');
  document.getElementById('system-info').textContent = JSON.stringify(info, null, 2);
}

document.getElementById('login-form').addEventListener('submit', async e => {
  e.preventDefault();
  const err = document.getElementById('login-error');
  err.classList.add('hidden');
  try {
    await login(
      document.getElementById('login-email').value.trim(),
      document.getElementById('login-password').value
    );
    showApp();
    switchSection('dashboard');
  } catch (ex) {
    err.textContent = ex.message;
    err.classList.remove('hidden');
  }
});

document.getElementById('token-use').addEventListener('click', async () => {
  const raw = document.getElementById('token-paste').value.trim().replace(/^Bearer\s+/i, '');
  if (!raw) return;
  setToken(raw);
  try {
    const me = await api('/api/v1/auth/me');
    if (me.role !== 'admin') throw new Error('Token non admin');
    document.getElementById('admin-email').textContent = me.email;
    showApp();
    switchSection('dashboard');
  } catch (ex) {
    setToken(null);
    document.getElementById('login-error').textContent = ex.message;
    document.getElementById('login-error').classList.remove('hidden');
  }
});

document.getElementById('logout-btn').addEventListener('click', () => {
  setToken(null);
  showLogin();
});

document.querySelectorAll('.nav-btn').forEach(btn => {
  btn.addEventListener('click', () => switchSection(btn.dataset.section));
});

(async function init() {
  const token = getToken();
  if (!token) { showLogin(); return; }
  try {
    const me = await api('/api/v1/auth/me');
    if (me.role !== 'admin') throw new Error('not admin');
    document.getElementById('admin-email').textContent = me.email;
    showApp();
    switchSection('dashboard');
  } catch {
    showLogin();
  }
})();
