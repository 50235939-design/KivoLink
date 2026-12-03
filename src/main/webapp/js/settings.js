'use strict';

document.addEventListener('DOMContentLoaded', async () => {
  const user = await requireAuth();
  if (!user) return;

  const form = $('settings-form');
  if (!form) return;

  const prefs = loadPrefs();
  const field = (name) => form.elements[name];

  function fill() {
    if (field('accent_color')) field('accent_color').value = prefs.accent;
    if (field('particles_enabled')) field('particles_enabled').checked = prefs.particles;
    if (field('particles_direction')) field('particles_direction').value = prefs.particlesDir;
    if (field('particles_speed')) field('particles_speed').value = prefs.particlesSpeed;
    if (field('custom_cursor')) field('custom_cursor').checked = prefs.cursor;
    if (field('large_text')) field('large_text').checked = prefs.largeText;
    if (field('high_contrast')) field('high_contrast').checked = prefs.highContrast;
    if (field('reduce_motion')) field('reduce_motion').checked = prefs.calm;
    if (field('notify_posts')) field('notify_posts').checked = prefs.notifyPosts;
    if (field('notify_chat')) field('notify_chat').checked = prefs.notifyChat;
    if (field('ui_theme')) {
      field('ui_theme').value = document.documentElement.classList.contains('dark-mode') ? 'dark' : 'light';
    }
  }
  fill();

  if (typeof CustomCursor !== 'undefined' && !CustomCursor.available() && field('custom_cursor')) {
    field('custom_cursor').disabled = true;
    field('custom_cursor').checked = false;
    if ($('cursor-hint')) $('cursor-hint').hidden = false;
  }

  let toastTimer = null;
  form.addEventListener('change', () => {
    prefs.accent = field('accent_color').value;
    prefs.particles = field('particles_enabled').checked;
    prefs.particlesDir = field('particles_direction').value;
    prefs.particlesSpeed = field('particles_speed').value;
    if (!field('custom_cursor').disabled) prefs.cursor = field('custom_cursor').checked;
    prefs.largeText = field('large_text').checked;
    prefs.highContrast = field('high_contrast').checked;
    prefs.calm = field('reduce_motion').checked;
    prefs.notifyPosts = field('notify_posts').checked;
    prefs.notifyChat = field('notify_chat').checked;
    savePrefs(prefs);

    applyPrefs(prefs);
    const wantsDark = field('ui_theme').value === 'dark';
    applyTheme(wantsDark);
    try { localStorage.setItem(STORAGE_KEYS.theme, wantsDark ? 'dark' : 'light'); } catch (e) {}

    if (typeof refreshEffectPrefs === 'function') refreshEffectPrefs();
    if (typeof Particles !== 'undefined') {
      Particles.readColors();
      Particles.apply();
    }
    if (typeof CustomCursor !== 'undefined') CustomCursor.apply();

    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => showToast('Cambios guardados.', 'success'), 400);
  });

  new MutationObserver(() => {
    if (field('ui_theme')) {
      field('ui_theme').value = document.documentElement.classList.contains('dark-mode') ? 'dark' : 'light';
    }
  }).observe(document.documentElement, { attributes: true, attributeFilter: ['class'] });

  form.addEventListener('submit', (event) => {
    const action = form.getAttribute('action') || '';
    if (!BACKEND_ENABLED || action === '' || action === '#') {
      event.preventDefault();
      showToast('Tus preferencias ya están guardadas.', 'success');
    }
  });

  const passwordForm = $('password-form');
  if (passwordForm) {
    passwordForm.addEventListener('submit', async (event) => {
      if (!passwordForm.checkValidity()) {
        event.preventDefault();
        passwordForm.reportValidity();
        return;
      }
      if (passwordForm.elements.new_password.value !== passwordForm.elements.confirm_password.value) {
        event.preventDefault();
        setFormMessage('password-message', 'Las contraseñas nuevas no coinciden.', 'error');
        return;
      }

      // Con BACKEND_ENABLED = true, dejamos que el formulario envíe el POST al Servlet de Java
      if (BACKEND_ENABLED) return;

      event.preventDefault();
      const result = await AuthService.changePassword(
        passwordForm.elements.current_password.value,
        passwordForm.elements.new_password.value
      );
      if (!result.ok) {
        setFormMessage('password-message', result.error, 'error');
        showToast(result.error, 'error');
        return;
      }
      passwordForm.reset();
      setFormMessage('password-message', 'Contraseña actualizada correctamente.', 'success');
      showToast('Contraseña actualizada.', 'success');
    });
  }
});