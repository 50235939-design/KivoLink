'use strict';

const TICKETS_KEY = 'kivolink_tickets';

const SupportService = {
  async submit(data) {
    let tickets = [];
    try { tickets = JSON.parse(localStorage.getItem(TICKETS_KEY)) || []; } catch (e) {}
    const ticket = {
      id: 'KL-' + String(Date.now()).slice(-6),
      email: data.email.trim().toLowerCase(),
      topic: data.topic,
      message: data.message.trim(),
      createdAt: Date.now()
    };
    tickets.push(ticket);
    try { localStorage.setItem(TICKETS_KEY, JSON.stringify(tickets)); } catch (e) {}
    return { ok: true, ticket: ticket };
  }
};

document.addEventListener('DOMContentLoaded', async () => {
  const form = $('support-form');
  if (!form) return;
  const message = $('support-message');
  const counter = $('support-count');

  const user = await AuthService.getCurrentUser();
  if (user && user.email && form.elements.user_email) {
    form.elements.user_email.value = user.email;
  }

  if (message && counter) {
    message.addEventListener('input', () => {
      counter.textContent = message.value.length + ' / 1000';
    });
  }

  form.addEventListener('submit', async (event) => {
    if (!form.checkValidity()) {
      event.preventDefault();
      form.reportValidity();
      setFormMessage('support-feedback', 'Revisa los campos obligatorios.', 'error');
      return;
    }

    // Si en el futuro conectás un servlet real en el action del form, lo deja pasar
    const action = form.getAttribute('action') || '';
    if (BACKEND_ENABLED && action && action !== '#' && !action.endsWith('.php')) {
      return;
    }

    event.preventDefault();
    const button = $('support-submit');
    if (button) button.disabled = true;
    form.setAttribute('aria-busy', 'true');

    const result = await SupportService.submit({
      email: form.elements.user_email.value,
      topic: form.elements.support_topic.value,
      message: message.value
    });

    form.removeAttribute('aria-busy');
    if (!result.ok) {
      if (button) button.disabled = false;
      setFormMessage('support-feedback', 'No se pudo enviar. Inténtalo de nuevo.', 'error');
      return;
    }

    if ($('ticket-id')) $('ticket-id').textContent = 'Ticket ' + result.ticket.id;
    form.hidden = true;
    const success = $('support-success');
    if (success) {
      success.hidden = false;
      requestAnimationFrame(() => success.classList.add('is-shown'));
      success.focus();
    }
    showToast('Mensaje enviado con éxito.', 'success');
  });

  if ($('support-again')) {
    $('support-again').addEventListener('click', () => {
      form.reset();
      if (user && user.email && form.elements.user_email) {
        form.elements.user_email.value = user.email;
      }
      if (counter) counter.textContent = '0 / 1000';
      button_reset();
      if ($('support-success')) {
        $('support-success').hidden = true;
        $('support-success').classList.remove('is-shown');
      }
      form.hidden = false;
      if (form.elements.user_email) form.elements.user_email.focus();
    });
  }

  function button_reset() {
    if ($('support-submit')) $('support-submit').disabled = false;
    setFormMessage('support-feedback', '', 'error');
  }
});