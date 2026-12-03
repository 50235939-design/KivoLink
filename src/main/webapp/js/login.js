'use strict';

document.addEventListener('DOMContentLoaded', async () => {
  const ctx = getContextPath();

  // Si hay sesión activa desde Java, redirige al inicio; si no, limpia rastros viejos de localStorage
  if (window.KIVOLINK_USER && window.KIVOLINK_USER.name) {
    window.location.replace(ctx + '/index.jsp');
    return;
  } else {
    await AuthService.logout();
  }

  const form = $('login-form');
  if (!form) return;
  const submitButton = $('login-submit');

  form.addEventListener('submit', async (event) => {
    if (!form.checkValidity()) {
      event.preventDefault();
      form.reportValidity();
      return;
    }

    // Con BACKEND_ENABLED = true, dejamos que el formulario envíe el POST normal al Servlet
    if (BACKEND_ENABLED) {
      if (submitButton) submitButton.disabled = true;
      form.setAttribute('aria-busy', 'true');
      return;
    }

    event.preventDefault();
    if (submitButton) submitButton.disabled = true;
    form.setAttribute('aria-busy', 'true');
    setFormMessage('login-message', '', 'error');

    const result = await AuthService.login(form.elements.user_email.value, form.elements.user_password.value);

    form.removeAttribute('aria-busy');
    if (!result.ok) {
      if (submitButton) submitButton.disabled = false;
      setFormMessage('login-message', result.error, 'error');
      showToast(result.error, 'error');
      form.elements.user_password.focus();
      return;
    }
    showToast('¡Bienvenido de nuevo, ' + result.user.username + '!', 'success');
    setTimeout(() => { navigateTo(ctx + '/index.jsp'); }, 900);
  });
});