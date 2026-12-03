'use strict';

document.addEventListener('DOMContentLoaded', () => {
  const ctx = getContextPath();

  // Si ya hay sesión activa desde Java, redirige al inicio
  if (window.KIVOLINK_USER && window.KIVOLINK_USER.name) {
    window.location.replace(ctx + '/index.jsp');
    return;
  }

  const form = $('register-form');
  if (!form) return;
  const submitButton = $('register-submit');

  const birthInput = form.elements.birth_date || form.elements.FechaNacimiento;
  if (birthInput) {
    birthInput.max = new Date().toISOString().split('T')[0];
  }

  form.addEventListener('submit', async (event) => {
    if (!form.checkValidity()) {
      event.preventDefault();
      form.reportValidity();
      return;
    }

    // Con BACKEND_ENABLED = true, dejamos que el formulario haga POST normal al Servlet
    if (BACKEND_ENABLED) {
      if (submitButton) submitButton.disabled = true;
      form.setAttribute('aria-busy', 'true');
      return;
    }

    event.preventDefault();
    if (submitButton) submitButton.disabled = true;
    form.setAttribute('aria-busy', 'true');
    setFormMessage('register-message', '', 'error');

    const result = await AuthService.register({
      username: (form.elements.full_name || form.elements.usuario).value,
      gender: (form.elements.gender || form.elements.genero).value,
      email: (form.elements.user_email || form.elements.email).value,
      password: (form.elements.user_password || form.elements.password).value,
      birthDate: birthInput ? birthInput.value : '',
      province: (form.elements.province || form.elements.provincia).value
    });

    form.removeAttribute('aria-busy');
    if (!result.ok) {
      if (submitButton) submitButton.disabled = false;
      setFormMessage('register-message', result.error, 'error');
      showToast(result.error, 'error');
      return;
    }

    setFormMessage('register-message', '¡Registro exitoso! Redirigiendo a Iniciar Sesión…', 'success');
    showToast('¡Registro exitoso! Ahora inicia sesión.', 'success');
    form.reset();
    setTimeout(() => { navigateTo(ctx + '/vistas/login.jsp'); }, 1200);
  });
});