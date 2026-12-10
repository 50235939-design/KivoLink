'use strict';

const BACKEND_ENABLED = true;

const STORAGE_KEYS = {
  users: 'kivolink_users',
  session: 'kivolink_active_session',
  theme: 'kivolink_theme',
  prefs: 'kivolink_prefs'
};

function getContextPath() {
  return window.KIVOLINK_CONTEXT || '';
}

function navigateTo(url) {
  if (window.KivoFx) window.KivoFx.transitionTo(url);
  else window.location.href = url;
}

const DEFAULT_PREFS = {
  largeText: false, highContrast: false, calm: false,
  notifyPosts: true, notifyChat: true,
  particles: true, particlesDir: 'right', particlesSpeed: 'normal', cursor: true,
  accent: 'neon'
};

function loadPrefs() {
  try { return Object.assign({}, DEFAULT_PREFS, JSON.parse(localStorage.getItem(STORAGE_KEYS.prefs))); }
  catch (e) { return Object.assign({}, DEFAULT_PREFS); }
}

function savePrefs(prefs) {
  try { localStorage.setItem(STORAGE_KEYS.prefs, JSON.stringify(prefs)); } catch (e) {}
}

function applyPrefs(prefs) {
  const html = document.documentElement;
  html.classList.toggle('pref-large-text', prefs.largeText);
  html.classList.toggle('pref-contrast', prefs.highContrast);
  html.classList.toggle('pref-calm', prefs.calm);

  if (prefs.accent && prefs.accent !== 'neon') html.setAttribute('data-accent', prefs.accent);
  else html.removeAttribute('data-accent');
}

function isReducedMotion() {
  return window.matchMedia('(prefers-reduced-motion: reduce)').matches ||
         document.documentElement.classList.contains('pref-calm');
}

const $ = (id) => document.getElementById(id);

const AuthService = {
  _readUsers() {
    try { return JSON.parse(localStorage.getItem(STORAGE_KEYS.users)) || []; }
    catch (e) { return []; }
  },
  _writeUsers(users) {
    try { localStorage.setItem(STORAGE_KEYS.users, JSON.stringify(users)); return true; }
    catch (e) { return false; }
  },
  _normalizeEmail(email) {
    return String(email || '').trim().toLowerCase();
  },
  _getSavedAvatar(email, username) {
    try {
      const normEmail = this._normalizeEmail(email);
      if (normEmail) {
        const byEmail = localStorage.getItem('kivolink_avatar_' + normEmail);
        if (byEmail && byEmail.startsWith('data:image/')) return byEmail;
      }
      const normName = String(username || '').trim().toLowerCase();
      if (normName) {
        const byName = localStorage.getItem('kivolink_avatar_' + normName);
        if (byName && byName.startsWith('data:image/')) return byName;
      }
    } catch (e) {}
    return null;
  },
  _getSavedNickname(username) {
    try {
      const normName = String(username || '').trim().toLowerCase();
      if (normName) {
        const nick = localStorage.getItem('kivolink_nickname_' + normName);
        if (nick && nick.trim()) return nick.trim();
      }
    } catch (e) {}
    return '';
  },

  async register(data) {
    const users = this._readUsers();
    const email = this._normalizeEmail(data.email);
    if (users.some((u) => u.email === email)) {
      return { ok: false, error: 'Este correo ya está registrado. Inicia sesión.' };
    }
    users.push({
      id: 'usr_' + Date.now(),
      username: data.username.trim(),
      gender: data.gender,
      email: email,
      password: data.password,
      birthDate: data.birthDate,
      province: data.province,
      phone: '',
      avatar: null
    });
    return this._writeUsers(users)
      ? { ok: true }
      : { ok: false, error: 'No se pudo guardar la cuenta en este dispositivo.' };
  },

  async login(email, password) {
    const user = this._readUsers().find(
      (u) => u.email === this._normalizeEmail(email) && u.password === password
    );
    if (!user) return { ok: false, error: 'Correo o contraseña incorrectos.' };
    try { localStorage.setItem(STORAGE_KEYS.session, user.id); } catch (e) {}
    return { ok: true, user: user };
  },

  async logout() {
    try { localStorage.removeItem(STORAGE_KEYS.session); } catch (e) {}
    return { ok: true };
  },

  async getCurrentUser() {
    if (window.KIVOLINK_USER && window.KIVOLINK_USER.name) {
      const email = this._normalizeEmail(window.KIVOLINK_USER.email);
      const localMatch = this._readUsers().find((u) => u.email === email);
      const savedAvatar = this._getSavedAvatar(window.KIVOLINK_USER.email, window.KIVOLINK_USER.name);
      const savedNickname = this._getSavedNickname(window.KIVOLINK_USER.name);
      return Object.assign({}, localMatch || {}, {
        id: localMatch ? localMatch.id : 'java_session_user',
        username: window.KIVOLINK_USER.name,
        nickname: savedNickname || (localMatch ? localMatch.nickname : '') || '',
        email: window.KIVOLINK_USER.email || '',
        avatar: savedAvatar || (localMatch ? localMatch.avatar : null)
      });
    }

    let id = null;
    try { id = localStorage.getItem(STORAGE_KEYS.session); } catch (e) {}
    if (!id) return null;
    const found = this._readUsers().find((u) => u.id === id) || null;
    if (found) {
      const savedAvatar = this._getSavedAvatar(found.email, found.username);
      if (savedAvatar) found.avatar = savedAvatar;
      const savedNickname = this._getSavedNickname(found.username);
      if (savedNickname) found.nickname = savedNickname;
    }
    return found;
  },

  async updateUser(changes) {
    const current = await this.getCurrentUser();
    if (!current) return { ok: false, error: 'No hay sesión activa.' };
    const users = this._readUsers();
    const index = users.findIndex((u) => u.id === current.id || u.email === current.email);
    if (index !== -1) {
      Object.assign(users[index], changes);
      this._writeUsers(users);
      return { ok: true, user: users[index] };
    }
    return { ok: true, user: Object.assign({}, current, changes) };
  },

  async changePassword(currentPassword, newPassword) {
    const current = await this.getCurrentUser();
    if (!current) return { ok: false, error: 'No hay sesión activa.' };
    if (current.password && current.password !== currentPassword) {
      return { ok: false, error: 'La contraseña actual no es correcta.' };
    }
    return this.updateUser({ password: newPassword });
  },

  async deleteAccount() {
    const current = await this.getCurrentUser();
    if (!current) return { ok: false, error: 'No hay sesión activa.' };
    this._writeUsers(this._readUsers().filter((u) => u.id !== current.id));
    await this.logout();
    return { ok: true };
  }
};

function getSavedTheme() {
  try { return localStorage.getItem(STORAGE_KEYS.theme); } catch (e) { return null; }
}

function applyTheme(isDark) {
  document.documentElement.classList.toggle('dark-mode', isDark);
  const button = $('theme-toggle');
  if (button) {
    button.textContent = isDark ? '☀️' : '🌙';
    button.setAttribute('aria-pressed', String(isDark));
    button.setAttribute('aria-label', isDark ? 'Cambiar a modo claro' : 'Cambiar a modo oscuro');
  }
}

function initTheme() {
  applyTheme(document.documentElement.classList.contains('dark-mode'));

  const button = $('theme-toggle');
  if (button) {
    button.addEventListener('click', () => {
      const isDark = !document.documentElement.classList.contains('dark-mode');
      applyTheme(isDark);
      try { localStorage.setItem(STORAGE_KEYS.theme, isDark ? 'dark' : 'light'); } catch (e) {}
    });
  }

  window.addEventListener('storage', (event) => {
    if (event.key === STORAGE_KEYS.theme) applyTheme(event.newValue === 'dark');
  });
}

let toastTimer = null;
let toastHideTimer = null;

function showToast(message, type = 'success') {
  let toast = $('toast');
  if (!toast) {
    toast = document.createElement('div');
    toast.id = 'toast';
    toast.setAttribute('role', 'status');
    toast.setAttribute('aria-live', 'polite');
    toast.setAttribute('aria-atomic', 'true');
    document.body.appendChild(toast);
  }

  // Quitamos la clase 'toast' de base.css para evitar que estire el alto o pise estilos
  toast.className = 'kivo-toast';

  const isError = type === 'error' || type === 'danger';
  const finalBg = isError ? '#ff4d6d' : '#10b981';
  const textColor = isError ? '#ffffff' : '#061a12';

  const styles = {
    'position': 'fixed',
    'inset': 'auto 1.5rem 1.5rem auto',
    'top': 'auto',
    'left': 'auto',
    'bottom': '1.5rem',
    'right': '1.5rem',
    'width': 'fit-content',
    'min-width': '0',
    'max-width': 'calc(100vw - 3rem)',
    'height': 'auto',
    'min-height': '0',
    'max-height': 'none',
    'z-index': '10000',
    'display': 'inline-flex',
    'align-items': 'center',
    'gap': '0.55rem',
    'padding': '0.78rem 1.3rem',
    'border-radius': '999px',
    'background': finalBg,
    'color': textColor,
    'font-family': 'inherit',
    'font-weight': '700',
    'font-size': '0.94rem',
    'line-height': '1.25',
    'white-space': 'nowrap',
    'border': '2px solid #090b0f',
    'box-shadow': '0 0 0 2px rgba(9, 11, 15, 0.85), 0 12px 28px rgba(0, 0, 0, 0.55)',
    'opacity': '0',
    'transform': 'translateY(18px) scale(0.95)',
    'transition': 'opacity 0.28s cubic-bezier(0.22, 1, 0.36, 1), transform 0.32s cubic-bezier(0.22, 1, 0.36, 1)',
    'pointer-events': 'none'
  };

  for (const [prop, val] of Object.entries(styles)) {
    toast.style.setProperty(prop, val, 'important');
  }

  toast.textContent = (isError ? '⚠️ ' : '✓ ') + message;

  clearTimeout(toastTimer);
  clearTimeout(toastHideTimer);

  void toast.offsetWidth;
  toast.style.setProperty('opacity', '1', 'important');
  toast.style.setProperty('transform', 'translateY(0) scale(1)', 'important');

  toastTimer = setTimeout(() => {
    toast.style.setProperty('opacity', '0', 'important');
    toast.style.setProperty('transform', 'translateY(14px) scale(0.96)', 'important');
    toastHideTimer = setTimeout(() => {
      toast.remove();
    }, 320);
  }, 3200);
}

async function renderNavbarUser() {
  const slot = $('nav-user-slot');
  if (!slot) return;
  const ctx = getContextPath();
  const user = await AuthService.getCurrentUser();
  slot.replaceChildren();

  if (user) {
    const displayName = user.nickname || user.username;
    const link = document.createElement('a');
    link.className = 'btn-nav-avatar';
    link.href = ctx + '/vistas/dashboard.jsp';
    link.setAttribute('aria-label', 'Mi perfil: ' + displayName);
    link.title = displayName + ' (@' + user.username + ')';

    const circle = document.createElement('span');
    circle.className = 'nav-avatar-circle';
    circle.setAttribute('aria-hidden', 'true');
    if (user.avatar && String(user.avatar).startsWith('data:image/')) {
      circle.style.backgroundImage = 'url("' + user.avatar + '")';
      circle.style.backgroundSize = 'cover';
      circle.style.backgroundPosition = 'center';
    } else {
      circle.textContent = (displayName || 'U').charAt(0).toUpperCase();
    }

    const label = document.createElement('span');
    label.textContent = displayName;
    link.append(circle, label);
    slot.appendChild(link);
  } else {
    const link = document.createElement('a');
    link.className = 'btn-nav-login';
    link.href = ctx + '/vistas/login.jsp';
    link.textContent = 'Iniciar Sesión';
    slot.appendChild(link);
  }
}

async function initSidebar() {
  const sidebar = $('sidebar');
  const toggle = $('menu-toggle');
  const backdrop = $('sidebar-backdrop');
  if (!sidebar || !toggle) return;

  const ctx = getContextPath();
  const user = await AuthService.getCurrentUser();

  const profile = sidebar.querySelector('.sidebar-profile');
  const avatar = $('sidebar-avatar-box');
  const logoutBtn = $('sidebar-logout');
  const guestBox = $('sidebar-guest');

  if (user) {
    const displayName = user.nickname || user.username;
    if (profile) profile.classList.add('is-online');
    if ($('sidebar-name')) $('sidebar-name').textContent = displayName;
    if ($('sidebar-status')) $('sidebar-status').textContent = '@' + user.username;
    if ($('profile-name')) $('profile-name').textContent = displayName;

    if (user.avatar && String(user.avatar).startsWith('data:image/') && avatar) {
      avatar.style.backgroundImage = 'url("' + user.avatar + '")';
      avatar.style.backgroundSize = 'cover';
      avatar.style.backgroundPosition = 'center';
      if ($('sidebar-avatar')) $('sidebar-avatar').textContent = '';
    } else if ($('sidebar-avatar')) {
      $('sidebar-avatar').textContent = (displayName || 'U').charAt(0).toUpperCase();
    }
    if (logoutBtn) logoutBtn.hidden = false;
    if (guestBox) guestBox.hidden = true;
  } else {
    if (guestBox) guestBox.hidden = false;
    sidebar.querySelectorAll('[data-requires-auth]').forEach((link) => {
      link.setAttribute('href', ctx + '/vistas/login.jsp');
    });
  }

  const currentFile = window.location.pathname.split('/').pop() || 'index.jsp';
  sidebar.querySelectorAll('a.sidebar-link').forEach((link) => {
    const target = link.dataset.page || '';
    if (target && target === currentFile) link.setAttribute('aria-current', 'page');
  });

  const html = document.documentElement;
  function focusables() { return sidebar.querySelectorAll('a[href], button:not([hidden])'); }
  function openSidebar() {
    html.classList.add('sidebar-open');
    sidebar.removeAttribute('inert');
    toggle.setAttribute('aria-expanded', 'true');
    toggle.setAttribute('aria-label', 'Cerrar menú lateral');
    setTimeout(() => { const first = focusables()[0]; if (first) first.focus(); }, 60);
  }
  function closeSidebar(returnFocus = true) {
    html.classList.remove('sidebar-open');
    sidebar.setAttribute('inert', '');
    toggle.setAttribute('aria-expanded', 'false');
    toggle.setAttribute('aria-label', 'Abrir menú lateral');
    if (returnFocus) toggle.focus();
  }

  toggle.addEventListener('click', () => { html.classList.contains('sidebar-open') ? closeSidebar() : openSidebar(); });
  if ($('sidebar-close')) $('sidebar-close').addEventListener('click', () => closeSidebar());
  if (backdrop) backdrop.addEventListener('click', () => closeSidebar());

  document.addEventListener('keydown', (event) => {
    if (!html.classList.contains('sidebar-open')) return;
    if (event.key === 'Escape') { closeSidebar(); return; }
    if (event.key !== 'Tab') return;
    const items = focusables();
    const first = items[0];
    const last = items[items.length - 1];
    if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last.focus(); }
    else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first.focus(); }
  });

  sidebar.addEventListener('click', (event) => {
    if (event.target.closest('a[href]')) closeSidebar(false);
  });

  if (logoutBtn) {
    logoutBtn.addEventListener('click', async (e) => {
      e.preventDefault();
      closeSidebar(false);
      await AuthService.logout();
      showToast('Cerrando sesión...', 'success');
      setTimeout(() => navigateTo(ctx + '/logout'), 400);
    });
  }
}

async function requireAuth() {
  const user = await AuthService.getCurrentUser();
  if (!user) {
    window.location.replace(getContextPath() + '/vistas/login.jsp');
    return null;
  }
  return user;
}

function initPlaceholderLinks() {
  document.addEventListener('click', (event) => {
    const link = event.target.closest && event.target.closest('[data-soon]');
    if (!link) return;
    event.preventDefault();
    showToast(link.dataset.soon + ': documento disponible próximamente.', 'success');
  });
}

function setFormMessage(id, text, type) {
  const box = $(id);
  if (!box) return;
  box.textContent = text;
  box.className = 'form-message' + (type === 'success' ? ' success' : '');
}

function initScrollReveal() {
  const items = document.querySelectorAll('.reveal');
  if (!items.length) return;

  const reduceMotion = isReducedMotion();

  if (!('IntersectionObserver' in window) || reduceMotion) {
    items.forEach((el) => el.classList.add('is-visible'));
    return;
  }

  items.forEach((el) => {
    const siblings = el.parentElement.querySelectorAll(':scope > .reveal');
    const position = Array.prototype.indexOf.call(siblings, el);
    el.style.setProperty('--reveal-delay', (Math.min(position, 4) * 0.08) + 's');
  });

  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (!entry.isIntersecting) return;
      const el = entry.target;
      el.classList.add('is-visible');
      observer.unobserve(el);

      setTimeout(() => {
        el.classList.remove('reveal', 'is-visible');
        el.style.removeProperty('--reveal-delay');
      }, 1200);
    });
  }, { threshold: 0.12, rootMargin: '0px 0px -40px 0px' });

  items.forEach((el) => observer.observe(el));
}

function initCountUp() {
  const numbers = document.querySelectorAll('[data-count]');
  if (!numbers.length) return;
  const finalValue = (el) => Number(el.dataset.count);
  if (!('IntersectionObserver' in window) || isReducedMotion()) {
    numbers.forEach((el) => { el.firstChild.textContent = finalValue(el).toLocaleString('es'); });
    return;
  }
  const observer = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (!entry.isIntersecting) return;
      observer.unobserve(entry.target);
      const el = entry.target; const end = finalValue(el); const start = performance.now(); const duration = 1400;
      (function tick(now) {
        const progress = Math.min(1, (now - start) / duration);
        el.firstChild.textContent = Math.round(end * (1 - Math.pow(1 - progress, 3))).toLocaleString('es');
        if (progress < 1) requestAnimationFrame(tick);
      })(start);
    });
  }, { threshold: 0.4 });
  numbers.forEach((el) => observer.observe(el));
}

document.addEventListener('DOMContentLoaded', () => {
  initTheme();
  initSidebar();
  initPlaceholderLinks();
  renderNavbarUser();
  initScrollReveal();
  initCountUp();
});

// Cargar el mini robot de Botpress v5.0 en toda la web
(function() {
  const script1 = document.createElement('script');
  script1.src = 'https://botpress.cloud';
  document.body.appendChild(script1);

  script1.onload = function() {
    const script2 = document.createElement('script');
    script2.src = 'https://bpcontent.cloud';
    script2.defer = true;
    document.body.appendChild(script2);

    script2.onload = function() {
      if (window.botpress) {
        window.botpress.on('webchat:ready', () => {
          window.botpress.updateUser({
            data: {
              paginaActual: window.location.pathname,
              tituloPagina: document.title
            }
          });
        });
      }
    };
  };
})();