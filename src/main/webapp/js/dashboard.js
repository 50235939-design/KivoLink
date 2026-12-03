'use strict';

(function () {
  function getUserKey() {
    const u = window.KIVOLINK_USER;
    if (!u) return 'guest';
    const raw = (u.email && u.email.trim()) || (u.name && u.name.trim()) || 'guest';
    return raw.toLowerCase();
  }

  function avatarStorageKey(key) {
    return 'kivolink_avatar_' + (key || getUserKey());
  }

  function phoneStorageKey(key) {
    return 'kivolink_phone_' + (key || getUserKey());
  }

  function notify(msg, type) {
    if (typeof window.showToast === 'function') {
      window.showToast(msg, type || 'info');
    }
  }

  function renderAvatar(dataUrl) {
    if (!dataUrl) return;

    const preview = document.getElementById('avatar-preview');
    if (preview) {
      preview.innerHTML = '';
      const img = document.createElement('img');
      img.src = dataUrl;
      img.alt = 'Foto de perfil';
      preview.appendChild(img);
    }

    const sidebarAvatar = document.getElementById('sidebar-avatar');
    if (sidebarAvatar) {
      sidebarAvatar.innerHTML = '';
      const img = document.createElement('img');
      img.src = dataUrl;
      img.alt = '';
      sidebarAvatar.appendChild(img);
    }

    const navSlot = document.getElementById('nav-user-slot');
    if (navSlot) {
      const navCircle = navSlot.querySelector('.nav-avatar-circle');
      if (navCircle) {
        navCircle.textContent = '';
        navCircle.style.backgroundImage = 'url("' + dataUrl + '")';
        navCircle.style.backgroundSize = 'cover';
        navCircle.style.backgroundPosition = 'center';
      } else {
        const navAvatar =
          navSlot.querySelector('[class*="avatar"]') ||
          Array.from(navSlot.querySelectorAll('span')).find(
            (el) => el.children.length === 0 && el.textContent.trim().length === 1
          );
        if (navAvatar) {
          navAvatar.innerHTML = '';
          const img = document.createElement('img');
          img.src = dataUrl;
          img.alt = '';
          navAvatar.appendChild(img);
        }
      }
    }
  }

  function loadImageFromFile(file) {
    return new Promise((resolve, reject) => {
      const reader = new FileReader();
      reader.onerror = () => reject(new Error('No se pudo leer la imagen.'));
      reader.onload = (e) => {
        const img = new Image();
        img.onerror = () => reject(new Error('Archivo de imagen inválido.'));
        img.onload = () => resolve(img);
        img.src = e.target.result;
      };
      reader.readAsDataURL(file);
    });
  }

  function initAvatarCropper() {
    const input = document.getElementById('avatar-input');
    const modal = document.getElementById('avatar-crop-modal');
    const stage = document.getElementById('crop-stage');
    const canvas = document.getElementById('crop-canvas');
    const zoomSlider = document.getElementById('crop-zoom');
    const zoomInBtn = document.getElementById('crop-zoom-in');
    const zoomOutBtn = document.getElementById('crop-zoom-out');
    const cancelBtn = document.getElementById('crop-cancel');
    const saveBtn = document.getElementById('crop-save');

    // Cargar foto guardada si existe
    const saved = localStorage.getItem(avatarStorageKey());
    if (saved) {
      renderAvatar(saved);
    }

    if (!input || !modal || !stage || !canvas || !zoomSlider) return;

    const ctx = canvas.getContext('2d');
    const VIEW_SIZE = 260;
    const CENTER = VIEW_SIZE / 2;
    const CROP_RADIUS = 120; // Círculo de 240px de diámetro

    let currentImg = null;
    let imgW = 0;
    let imgH = 0;
    let minScale = 1;
    let maxScale = 3;
    let scale = 1;
    let imgX = 0;
    let imgY = 0;
    let isDragging = false;
    let dragStartX = 0;
    let dragStartY = 0;
    let imgStartX = 0;
    let imgStartY = 0;

    function clampPosition() {
      if (!currentImg) return;
      const rw = imgW * scale;
      const rh = imgH * scale;

      const minX = CENTER + CROP_RADIUS - rw;
      const maxX = CENTER - CROP_RADIUS;
      const minY = CENTER + CROP_RADIUS - rh;
      const maxY = CENTER - CROP_RADIUS;

      imgX = Math.min(maxX, Math.max(minX, imgX));
      imgY = Math.min(maxY, Math.max(minY, imgY));
    }

    function drawCropCanvas() {
      if (!currentImg) return;

      ctx.clearRect(0, 0, VIEW_SIZE, VIEW_SIZE);

      // 1. Dibujar la imagen encuadrada
      ctx.drawImage(currentImg, imgX, imgY, imgW * scale, imgH * scale);

      // 2. Máscara oscura fuera del círculo
      ctx.save();
      ctx.beginPath();
      ctx.rect(0, 0, VIEW_SIZE, VIEW_SIZE);
      ctx.arc(CENTER, CENTER, CROP_RADIUS, 0, Math.PI * 2, true);
      ctx.fillStyle = 'rgba(7, 9, 13, 0.72)';
      ctx.fill();
      ctx.restore();

      // 3. Borde guía circular con el color de acento activo
      const accentColor =
        getComputedStyle(document.documentElement)
          .getPropertyValue('--color-accent')
          .trim() || '#e1ff00';

      ctx.save();
      ctx.beginPath();
      ctx.arc(CENTER, CENTER, CROP_RADIUS, 0, Math.PI * 2);
      ctx.strokeStyle = accentColor;
      ctx.lineWidth = 2.5;
      ctx.stroke();
      ctx.restore();
    }

    function setZoom(newScale) {
      if (!currentImg) return;
      const clampedScale = Math.min(maxScale, Math.max(minScale, newScale));

      const imgCenterX = (CENTER - imgX) / scale;
      const imgCenterY = (CENTER - imgY) / scale;

      scale = clampedScale;
      imgX = CENTER - imgCenterX * scale;
      imgY = CENTER - imgCenterY * scale;

      clampPosition();
      zoomSlider.value = String(scale);
      drawCropCanvas();
    }

    function openCropModal(img) {
      currentImg = img;
      imgW = img.naturalWidth || img.width || 240;
      imgH = img.naturalHeight || img.height || 240;

      const shortestSide = Math.max(1, Math.min(imgW, imgH));
      minScale = (CROP_RADIUS * 2) / shortestSide;
      maxScale = minScale * 3.5;
      scale = minScale;

      zoomSlider.min = String(minScale);
      zoomSlider.max = String(maxScale);
      zoomSlider.step = String((maxScale - minScale) / 200);
      zoomSlider.value = String(scale);

      imgX = CENTER - (imgW * scale) / 2;
      imgY = CENTER - (imgH * scale) / 2;
      clampPosition();

      modal.classList.add('is-open');
      modal.setAttribute('aria-hidden', 'false');
      drawCropCanvas();
      if (saveBtn) saveBtn.focus();
    }

    function closeCropModal() {
      modal.classList.remove('is-open');
      modal.setAttribute('aria-hidden', 'true');
      currentImg = null;
      isDragging = false;
      input.value = '';
    }

    input.addEventListener('change', async () => {
      const file = input.files && input.files[0];
      if (!file) return;

      if (!file.type || !file.type.startsWith('image/')) {
        notify('Seleccioná un archivo de imagen válido (JPG, PNG o WebP).', 'error');
        input.value = '';
        return;
      }

      if (file.size > 10 * 1024 * 1024) {
        notify('La imagen es demasiado pesada (máximo 10 MB).', 'error');
        input.value = '';
        return;
      }

      try {
        const img = await loadImageFromFile(file);
        openCropModal(img);
      } catch (err) {
        notify('No se pudo abrir la imagen seleccionada.', 'error');
        input.value = '';
      }
    });

    stage.addEventListener('pointerdown', (e) => {
      if (!currentImg) return;
      isDragging = true;
      dragStartX = e.clientX;
      dragStartY = e.clientY;
      imgStartX = imgX;
      imgStartY = imgY;
      stage.setPointerCapture(e.pointerId);
    });

    stage.addEventListener('pointermove', (e) => {
      if (!isDragging || !currentImg) return;
      imgX = imgStartX + (e.clientX - dragStartX);
      imgY = imgStartY + (e.clientY - dragStartY);
      clampPosition();
      drawCropCanvas();
    });

    function stopDragging(e) {
      if (!isDragging) return;
      isDragging = false;
      try {
        stage.releasePointerCapture(e.pointerId);
      } catch (err) {}
    }

    stage.addEventListener('pointerup', stopDragging);
    stage.addEventListener('pointercancel', stopDragging);

    stage.addEventListener(
      'wheel',
      (e) => {
        if (!currentImg) return;
        e.preventDefault();
        const step = (maxScale - minScale) * 0.08;
        setZoom(scale + (e.deltaY < 0 ? step : -step));
      },
      { passive: false }
    );

    zoomSlider.addEventListener('input', () => {
      setZoom(parseFloat(zoomSlider.value));
    });

    if (zoomInBtn) {
      zoomInBtn.addEventListener('click', () => {
        setZoom(scale + (maxScale - minScale) * 0.12);
      });
    }

    if (zoomOutBtn) {
      zoomOutBtn.addEventListener('click', () => {
        setZoom(scale - (maxScale - minScale) * 0.12);
      });
    }

    if (cancelBtn) {
      cancelBtn.addEventListener('click', closeCropModal);
    }

    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape' && modal.classList.contains('is-open')) {
        closeCropModal();
      }
    });

    if (saveBtn) {
      saveBtn.addEventListener('click', () => {
        if (!currentImg) return;

        const OUTPUT_SIZE = 320;
        const outCanvas = document.createElement('canvas');
        outCanvas.width = OUTPUT_SIZE;
        outCanvas.height = OUTPUT_SIZE;
        const outCtx = outCanvas.getContext('2d');

        const sx = (CENTER - CROP_RADIUS - imgX) / scale;
        const sy = (CENTER - CROP_RADIUS - imgY) / scale;
        const sSize = (CROP_RADIUS * 2) / scale;

        outCtx.drawImage(
          currentImg,
          sx,
          sy,
          sSize,
          sSize,
          0,
          0,
          OUTPUT_SIZE,
          OUTPUT_SIZE
        );

        const croppedDataUrl = outCanvas.toDataURL('image/jpeg', 0.88);
        localStorage.setItem(avatarStorageKey(), croppedDataUrl);
        renderAvatar(croppedDataUrl);
        closeCropModal();
        notify('Foto de perfil actualizada.', 'success');
      });
    }
  }

  function initFormPersistence() {
    const form = document.getElementById('profile-form');
    const phoneInput = document.getElementById('profile-phone');
    const emailInput = document.getElementById('profile-email-input');
    const userInput = document.getElementById('profile-username');

    if (phoneInput && !phoneInput.value) {
      const savedPhone = localStorage.getItem(phoneStorageKey());
      if (savedPhone) phoneInput.value = savedPhone;
    }

    if (!form) return;

    form.addEventListener('submit', () => {
      const oldKey = getUserKey();
      const newEmail = emailInput && emailInput.value.trim().toLowerCase();
      const newName = userInput && userInput.value.trim().toLowerCase();
      const newKey = newEmail || newName || oldKey;

      const currentAvatar = localStorage.getItem(avatarStorageKey(oldKey));
      if (currentAvatar && newKey !== oldKey) {
        localStorage.setItem(avatarStorageKey(newKey), currentAvatar);
        localStorage.removeItem(avatarStorageKey(oldKey));
      }

      if (phoneInput) {
        const phoneVal = phoneInput.value.trim();
        if (phoneVal) {
          localStorage.setItem(phoneStorageKey(newKey), phoneVal);
        } else {
          localStorage.removeItem(phoneStorageKey(newKey));
        }
        if (newKey !== oldKey) {
          localStorage.removeItem(phoneStorageKey(oldKey));
        }
      }
    });
  }

  function initTelemetry() {
    const box = document.getElementById('telemetry-box');
    if (!box) return;

    const data = {
      'tel-battery': 'Sin vincular (—%)',
      'tel-speed': 'En espera',
      'tel-sensors': '0 / 5 activos',
      'tel-version': 'v0.9-dev'
    };

    Object.keys(data).forEach((id) => {
      const el = document.getElementById(id);
      if (el) el.textContent = data[id];
    });

    box.setAttribute('aria-busy', 'false');
  }

  document.addEventListener('DOMContentLoaded', () => {
    initAvatarCropper();
    initFormPersistence();
    initTelemetry();
  });
})();