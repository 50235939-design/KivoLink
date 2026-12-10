<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String usuarioLogueado = (String) session.getAttribute("usuarioLogueado");
    String emailLogueado = (String) session.getAttribute("emailLogueado");
    boolean estaLogueado = (usuarioLogueado != null);
    String inicialUsuario = (estaLogueado && !usuarioLogueado.isEmpty())
            ? usuarioLogueado.substring(0, 1).toUpperCase()
            : "?";

    java.time.LocalDate hoy = java.time.LocalDate.now();
    String fechaMax10Anios = hoy.minusYears(10).toString();
    String fechaMin120Anios = hoy.minusYears(120).toString();

    String error = (String) request.getAttribute("error");
    if (error == null) {
        error = request.getParameter("error");
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Crear Cuenta — KivoLink</title>
  <meta name="description" content="Crea tu cuenta de KivoLink." />
  <meta name="theme-color" content="#090b0f" />
  <link rel="icon" href="${pageContext.request.contextPath}/images/logo.png" />

  <script>
    window.KIVOLINK_CONTEXT = "${pageContext.request.contextPath}";
    window.KIVOLINK_USER = <%= estaLogueado ? ("{ name: '" + usuarioLogueado.replace("'", "\\'") + "', email: '" + (emailLogueado != null ? emailLogueado.replace("'", "\\'") : "") + "' }") : "null" %>;
  </script>
  <script>try{if(localStorage.getItem('kivolink_theme')!=='light')document.documentElement.classList.add('dark-mode')}catch(e){document.documentElement.classList.add('dark-mode')}try{if(sessionStorage.getItem('kv_curtain'))document.documentElement.classList.add('curtain-cover')}catch(e){}try{var p=JSON.parse(localStorage.getItem('kivolink_prefs')||'{}');if(p.largeText)document.documentElement.classList.add('pref-large-text');if(p.highContrast)document.documentElement.classList.add('pref-contrast');if(p.calm)document.documentElement.classList.add('pref-calm');if(p.accent&&p.accent!=='neon')document.documentElement.setAttribute('data-accent',p.accent)}catch(e){}document.documentElement.classList.add('js')</script>

  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet" />

  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/base.css" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/forms.css" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/auth.css" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/fx.css" />
</head>
<body>
  <div class="curtain" aria-hidden="true">
    <span class="curtain-layer"><svg class="curtain-edge" viewBox="0 0 100 1000" preserveAspectRatio="none" focusable="false"><path d="M0 0 L55 0 C95 120 15 260 70 400 S100 640 40 760 S75 920 55 1000 L0 1000 Z"/></svg><svg class="curtain-edge curtain-edge-back" viewBox="0 0 100 1000" preserveAspectRatio="none" focusable="false"><path d="M0 0 L55 0 C95 120 15 260 70 400 S100 640 40 760 S75 920 55 1000 L0 1000 Z"/></svg></span>
    <span class="curtain-layer"><svg class="curtain-edge" viewBox="0 0 100 1000" preserveAspectRatio="none" focusable="false"><path d="M0 0 L55 0 C95 120 15 260 70 400 S100 640 40 760 S75 920 55 1000 L0 1000 Z"/></svg><svg class="curtain-edge curtain-edge-back" viewBox="0 0 100 1000" preserveAspectRatio="none" focusable="false"><path d="M0 0 L55 0 C95 120 15 260 70 400 S100 640 40 760 S75 920 55 1000 L0 1000 Z"/></svg></span>
    <span class="curtain-layer"><svg class="curtain-edge" viewBox="0 0 100 1000" preserveAspectRatio="none" focusable="false"><path d="M0 0 L55 0 C95 120 15 260 70 400 S100 640 40 760 S75 920 55 1000 L0 1000 Z"/></svg><svg class="curtain-edge curtain-edge-back" viewBox="0 0 100 1000" preserveAspectRatio="none" focusable="false"><path d="M0 0 L55 0 C95 120 15 260 70 400 S100 640 40 760 S75 920 55 1000 L0 1000 Z"/></svg></span>
  </div>

  <a class="skip-link" href="#main-content">Saltar al contenido principal</a>

  <div class="bg-grid" aria-hidden="true"></div>
  <canvas id="particles" class="particles" aria-hidden="true"></canvas>

  <div class="cursor-dot" aria-hidden="true"></div>
  <div class="cursor-ring" aria-hidden="true"></div>

  <audio id="bg-music" src="${pageContext.request.contextPath}/roxbury.mp3" loop preload="none"></audio>
  <button id="music-toggle" class="music-toggle" type="button" aria-pressed="false" aria-label="Encender la música de fondo">
    <span class="music-bars" aria-hidden="true"><i></i><i></i><i></i><i></i></span>
  </button>

  <div id="sidebar-backdrop" class="sidebar-backdrop" aria-hidden="true"></div>
  <aside id="sidebar" class="sidebar" aria-label="Menú lateral" inert>
    <div class="sidebar-top">
      <span class="sidebar-title">Menú</span>
      <button type="button" id="sidebar-close" class="sidebar-close" aria-label="Cerrar menú lateral">✕</button>
    </div>

    <section class="sidebar-profile" aria-label="Perfil del usuario">
      <a href="<%= estaLogueado ? (request.getContextPath() + "/vistas/dashboard.jsp") : (request.getContextPath() + "/vistas/login.jsp") %>" id="sidebar-avatar-box" class="sidebar-avatar" aria-label="Ver mi perfil">
        <span id="sidebar-avatar" aria-hidden="true"><%= inicialUsuario %></span>
        <i class="status-dot" aria-hidden="true"></i>
      </a>
      <div class="sidebar-user">
        <p id="sidebar-name" class="sidebar-name"><%= estaLogueado ? usuarioLogueado : "Invitado" %></p>
        <p id="sidebar-status" class="sidebar-status" title="<%= emailLogueado != null ? emailLogueado : "" %>"><%= estaLogueado ? "Conectado" : "No conectado" %></p>
      </div>
    </section>

    <div id="sidebar-guest" class="sidebar-guest" <%= estaLogueado ? "hidden" : "" %>>
      <a class="btn-primary" href="${pageContext.request.contextPath}/vistas/login.jsp">Iniciar sesión</a>
      <a class="btn-outline" href="${pageContext.request.contextPath}/vistas/register.jsp">Crear cuenta</a>
    </div>

    <nav aria-label="Secciones de la plataforma">
      <p class="sidebar-group-title">Plataforma</p>
      <ul class="sidebar-list">
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/index.jsp" data-page="index.jsp"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M3 11l9-8 9 8v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1z"/></svg><span>Inicio</span></a></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/posts.jsp" data-page="posts.jsp" data-requires-auth><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M4 4h16v12H8l-4 4z"/><path d="M8 9h8M8 12h5"/></svg><span>Publicaciones</span></a></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/device.jsp" data-page="device.jsp" data-requires-auth><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="6" y="6" width="12" height="12" rx="2"/><path d="M9 2v4M15 2v4M9 18v4M15 18v4M2 9h4M2 15h4M18 9h4M18 15h4"/></svg><span>Mi Dispositivo (ESP32)</span><span class="dev-badge sidebar-badge">En desarrollo</span></a></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/chat.jsp" data-page="chat.jsp" data-requires-auth><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M21 12a8 8 0 0 1-11.6 7.1L3 21l1.9-5.4A8 8 0 1 1 21 12z"/></svg><span>Chat Comunitario</span></a></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/help.jsp" data-page="help.jsp"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><circle cx="12" cy="12" r="10"/><path d="M9.5 9a2.5 2.5 0 1 1 3.5 2.3c-.7.4-1 1-1 1.7M12 17h.01"/></svg><span>Centro de Ayuda</span></a></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/settings.jsp" data-page="settings.jsp" data-requires-auth><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M4 6h8M16 6h4M4 12h4M12 12h8M4 18h10M18 18h2"/><circle cx="14" cy="6" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="16" cy="18" r="2"/></svg><span>Configuración de Cuenta</span></a></li>
      </ul>
    </nav>

    <% if (estaLogueado) { %>
    <div class="sidebar-footer">
      <a href="${pageContext.request.contextPath}/logout" id="sidebar-logout" class="sidebar-link sidebar-logout">
        <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"/></svg>
        <span>Cerrar Sesión</span>
      </a>
    </div>
    <% } %>
  </aside>

  <div class="page-wrapper">
    <header class="navbar">
      <div class="navbar-left">
        <button id="menu-toggle" class="menu-toggle" type="button" aria-expanded="false" aria-controls="sidebar" aria-label="Abrir menú lateral">
          <span class="menu-bar"></span><span class="menu-bar"></span><span class="menu-bar"></span>
        </button>
        <a class="brand" href="${pageContext.request.contextPath}/index.jsp" aria-label="KivoLink, ir al inicio">
          <img class="brand-logo-img" src="${pageContext.request.contextPath}/images/logo.png" alt="" width="40" height="32" />
          <span>KivoLink</span>
        </a>
      </div>

      <nav id="primary-nav" class="nav-links" aria-label="Navegación principal">
        <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp">Inicio</a>
        <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp#features">Características</a>
        <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp#impact">Impacto</a>
        <a class="nav-link" href="${pageContext.request.contextPath}/index.jsp#ai">Inteligencia Artificial</a>

        <div id="notif-wrap" class="notif-wrap" <%= estaLogueado ? "" : "hidden" %>>
          <button id="notif-btn" class="btn-theme notif-btn" type="button" aria-expanded="false" aria-controls="notif-panel" aria-label="Notificaciones">
            <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a1.9 1.9 0 0 0 3.4 0"/></svg>
            <span id="notif-badge" class="notif-badge" hidden>0</span>
          </button>
          <section id="notif-panel" class="notif-panel" aria-label="Panel de notificaciones" hidden>
            <header class="notif-head">
              <h2>Notificaciones</h2>
              <button type="button" id="notif-readall" class="btn-soft">Marcar todas como leídas</button>
            </header>
            <ul id="notif-list" class="notif-list"></ul>
            <p id="notif-empty" class="notif-empty" hidden>No tienes notificaciones nuevas.</p>
            <p class="notif-demo">Son avisos de ejemplo.</p>
          </section>
        </div>

        <div id="nav-user-slot" class="nav-user-slot">
          <% if (estaLogueado) { %>
            <a href="${pageContext.request.contextPath}/vistas/dashboard.jsp"
               class="nav-link"
               style="color: #888888;"
               title="<%= emailLogueado != null ? emailLogueado : usuarioLogueado %>">
              👤 <%= usuarioLogueado %>
            </a>
          <% } else { %>
            <a class="nav-link" href="${pageContext.request.contextPath}/vistas/login.jsp">Iniciar Sesión</a>
            <a class="btn-primary" href="${pageContext.request.contextPath}/vistas/register.jsp">Registrarse</a>
          <% } %>
        </div>

        <button id="theme-toggle" class="btn-theme" type="button" aria-pressed="false" aria-label="Cambiar a modo claro">☀️</button>
      </nav>
    </header>

    <main id="main-content">
      <div class="auth-container">
        <a class="btn-back" href="${pageContext.request.contextPath}/index.jsp">← Volver al Inicio</a>

        <div class="auth-card anim-load">
          <section class="form-panel form-panel-wide" aria-labelledby="register-title">
            <div class="form-header">
              <h1 id="register-title" class="glitch" data-scramble>Crear Cuenta</h1>
              <p>Completa tus datos para crear tu cuenta en KivoLink</p>
            </div>

            <form id="register-form" class="form" aria-describedby="register-message" action="${pageContext.request.contextPath}/registro" method="POST">
              <div class="form-row">
                <div class="form-group">
                  <label for="register-username">Usuario único (@user)</label>
                  <input type="text" id="register-username" name="usuario" placeholder="Ej. juanperez8"
                         value="${param.usuario}"
                         pattern="[a-zA-Z0-9._]+"
                         title="Solo letras, números, puntos o guiones bajos, sin espacios"
                         autocomplete="username" minlength="3" maxlength="30" aria-required="true" required />
                  <span class="form-hint">Único e irrepetible. Sin espacios.</span>
                </div>

                <div class="form-group">
                  <label for="register-nickname">Apodo (visible para todos)</label>
                  <input type="text" id="register-nickname" name="apodo" placeholder="Ej. Juan Pérez"
                         value="${param.apodo}"
                         autocomplete="nickname" minlength="2" maxlength="30" aria-required="true" required />
                  <span class="form-hint">Podrás cambiarlo cuando quieras en tu perfil.</span>
                </div>
              </div>

              <div class="form-row">
                <div class="form-group">
                  <label for="register-email">Correo Electrónico</label>
                  <input type="email" id="register-email" name="email" placeholder="correo@ejemplo.com"
                         value="${param.email}"
                         autocomplete="email" maxlength="254" aria-required="true" required />
                </div>

                <div class="form-group">
                  <label for="register-gender">Género</label>
                  <select id="register-gender" name="genero" aria-required="true" required>
                    <option value="" disabled ${empty param.genero ? 'selected' : ''}>Selecciona una opción</option>
                    <option value="Masculino" ${param.genero == 'Masculino' ? 'selected' : ''}>Masculino</option>
                    <option value="Femenino" ${param.genero == 'Femenino' ? 'selected' : ''}>Femenino</option>
                    <option value="No binario" ${param.genero == 'No binario' ? 'selected' : ''}>No binario</option>
                    <option value="Prefiero no decir" ${param.genero == 'Prefiero no decir' ? 'selected' : ''}>Prefiero no decir</option>
                  </select>
                </div>
              </div>

              <div class="form-group">
                <label for="register-password">Contraseña</label>
                <input type="password" id="register-password" name="password" placeholder="Mínimo 8 caracteres"
                       autocomplete="new-password" minlength="8" maxlength="64" aria-describedby="password-hint" aria-required="true" required />
                <span id="password-hint" class="form-hint">Usa al menos 8 caracteres.</span>
              </div>

              <div class="form-row">
                <div class="form-group">
                  <label for="register-birth-date">Fecha de Nacimiento</label>
                  <input type="date" id="register-birth-date" name="FechaNacimiento" value="${param.FechaNacimiento}" min="<%= fechaMin120Anios %>" max="<%= fechaMax10Anios %>" autocomplete="bday" aria-required="true" required />
                </div>

                <div class="form-group">
                  <label for="register-province">Provincia / Región</label>
                  <select id="register-province" name="provincia" autocomplete="address-level1" aria-required="true" required>
                    <option value="" disabled ${empty param.provincia ? 'selected' : ''}>Selecciona tu provincia</option>
                    <option value="Buenos Aires" ${param.provincia == 'Buenos Aires' ? 'selected' : ''}>Buenos Aires</option>
                    <option value="CABA" ${param.provincia == 'CABA' ? 'selected' : ''}>Ciudad Autónoma de Buenos Aires</option>
                    <option value="Catamarca" ${param.provincia == 'Catamarca' ? 'selected' : ''}>Catamarca</option>
                    <option value="Chaco" ${param.provincia == 'Chaco' ? 'selected' : ''}>Chaco</option>
                    <option value="Chubut" ${param.provincia == 'Chubut' ? 'selected' : ''}>Chubut</option>
                    <option value="Córdoba" ${param.provincia == 'Córdoba' ? 'selected' : ''}>Córdoba</option>
                    <option value="Corrientes" ${param.provincia == 'Corrientes' ? 'selected' : ''}>Corrientes</option>
                    <option value="Entre Ríos" ${param.provincia == 'Entre Ríos' ? 'selected' : ''}>Entre Ríos</option>
                    <option value="Formosa" ${param.provincia == 'Formosa' ? 'selected' : ''}>Formosa</option>
                    <option value="Jujuy" ${param.provincia == 'Jujuy' ? 'selected' : ''}>Jujuy</option>
                    <option value="La Pampa" ${param.provincia == 'La Pampa' ? 'selected' : ''}>La Pampa</option>
                    <option value="La Rioja" ${param.provincia == 'La Rioja' ? 'selected' : ''}>La Rioja</option>
                    <option value="Mendoza" ${param.provincia == 'Mendoza' ? 'selected' : ''}>Mendoza</option>
                    <option value="Misiones" ${param.provincia == 'Misiones' ? 'selected' : ''}>Misiones</option>
                    <option value="Neuquén" ${param.provincia == 'Neuquén' ? 'selected' : ''}>Neuquén</option>
                    <option value="Río Negro" ${param.provincia == 'Río Negro' ? 'selected' : ''}>Río Negro</option>
                    <option value="Salta" ${param.provincia == 'Salta' ? 'selected' : ''}>Salta</option>
                    <option value="San Juan" ${param.provincia == 'San Juan' ? 'selected' : ''}>San Juan</option>
                    <option value="San Luis" ${param.provincia == 'San Luis' ? 'selected' : ''}>San Luis</option>
                    <option value="Santa Cruz" ${param.provincia == 'Santa Cruz' ? 'selected' : ''}>Santa Cruz</option>
                    <option value="Santa Fe" ${param.provincia == 'Santa Fe' ? 'selected' : ''}>Santa Fe</option>
                    <option value="Santiago del Estero" ${param.provincia == 'Santiago del Estero' ? 'selected' : ''}>Santiago del Estero</option>
                    <option value="Tierra del Fuego" ${param.provincia == 'Tierra del Fuego' ? 'selected' : ''}>Tierra del Fuego</option>
                    <option value="Tucumán" ${param.provincia == 'Tucumán' ? 'selected' : ''}>Tucumán</option>
                  </select>
                </div>
              </div>

              <p id="register-message" class="form-message" role="alert" aria-live="assertive" style="<%= error != null ? "color: #ff5c77;" : "" %>">
                <% if ("usuario_duplicado".equals(error)) { %>
                  El nombre de usuario ya está en uso. Elige otro.
                <% } else if ("mail_duplicado".equals(error)) { %>
                  Este correo electrónico ya está registrado.
                <% } else if ("edad_minima".equals(error)) { %>
                  Debés tener al menos 10 años para crear una cuenta en KivoLink.
                <% } else if ("bd".equals(error)) { %>
                  Ocurrió un error en el servidor. Inténtalo nuevamente.
                <% } %>
              </p>

              <button type="submit" id="register-submit" class="btn-submit">Crear mi Cuenta</button>
            </form>

            <div class="form-footer">
              <p>¿Ya tienes una cuenta? <a href="${pageContext.request.contextPath}/vistas/login.jsp">Inicia sesión aquí</a></p>
            </div>
          </section>
        </div>
      </div>
    </main>

    <footer class="footer">
      <script src="https://cdn.jsdelivr.net/npm/@lottiefiles/lottie-player@2.0.8/dist/lottie-player.js" defer></script>
      <div class="footer-panel">
        <div class="footer-grid">
          <div class="footer-brand">
            <a class="brand" href="${pageContext.request.contextPath}/index.jsp" aria-label="KivoLink, ir al inicio"><img class="brand-logo-img" src="${pageContext.request.contextPath}/images/logo.png" alt="" width="40" height="32" /><span>KivoLink</span></a>
            <p>Un guante inteligente y barato que convierte las señas en voz y texto al instante.</p>
            <ul class="social-list">
              <li><a class="social-link is-brand" href="https://www.instagram.com/kivolink_/" target="_blank" rel="noopener noreferrer" aria-label="Instagram del proyecto KivoLink @kivolink.fatima (se abre en una pestaña nueva)"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="0.6" fill="currentColor"/></svg><span>@kivolink_</span></a></li>
            </ul>
          </div>

          <nav aria-label="Explorar">
            <h2 class="footer-title">Explorar</h2>
            <ul class="footer-list">
              <li><a href="${pageContext.request.contextPath}/index.jsp#features">Características</a></li>
              <li><a href="${pageContext.request.contextPath}/index.jsp#impact">Impacto social</a></li>
              <li><a href="${pageContext.request.contextPath}/index.jsp#ai">Inteligencia Artificial</a></li>
              <li><a href="${pageContext.request.contextPath}/index.jsp#cases">Casos de éxito</a></li>
            </ul>
          </nav>

          <nav aria-label="Comunidad y soporte">
            <h2 class="footer-title">Plataforma</h2>
            <ul class="footer-list">
              <li><a href="${pageContext.request.contextPath}/vistas/posts.jsp">Publicaciones</a></li>
              <li><a href="${pageContext.request.contextPath}/vistas/chat.jsp">Chat Comunitario</a></li>
              <li><a href="${pageContext.request.contextPath}/vistas/device.jsp">Mi Dispositivo</a></li>
              <li><a href="${pageContext.request.contextPath}/vistas/help.jsp">Centro de Ayuda</a></li>
            </ul>
          </nav>

          <nav aria-label="Información legal">
            <h2 class="footer-title">Legal</h2>
            <ul class="footer-list">
              <li><a href="#" data-soon="Políticas de Privacidad">Políticas de Privacidad</a></li>
              <li><a href="#" data-soon="Términos de Servicio">Términos de Servicio</a></li>
              <li class="footer-note">Todos los derechos reservados - KivoLink</li>
            </ul>
          </nav>
        </div>

        <div class="footer-social">
          <h2 class="footer-title">Equipo de desarrollo</h2>
          <ul class="social-list">
            <li><a class="social-link" href="https://www.instagram.com/frcqce__/" target="_blank" rel="noopener noreferrer" aria-label="Instagram @frcqce__ (se abre en una pestaña nueva)"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="0.6" fill="currentColor"/></svg><span>@frcqce__</span></a></li>
            <li><a class="social-link" href="https://www.instagram.com/leandrooo_ooo777/" target="_blank" rel="noopener noreferrer" aria-label="Instagram @leandrooo_ooo777 (se abre en una pestaña nueva)"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="0.6" fill="currentColor"/></svg><span>@leandrooo_ooo777</span></a></li>
            <li><a class="social-link" href="https://www.instagram.com/valentincrak09/" target="_blank" rel="noopener noreferrer" aria-label="Instagram @valentincrak09 (se abre en una pestaña nueva)"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="0.6" fill="currentColor"/></svg><span>@valentincrak09</span></a></li>
            <li><a class="social-link" href="https://www.instagram.com/roman.ct.24/" target="_blank" rel="noopener noreferrer" aria-label="Instagram @roman.ct.24 (se abre en una pestaña nueva)"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="0.6" fill="currentColor"/></svg><span>@roman.ct.24</span></a></li>
            <li><a class="social-link" href="https://www.instagram.com/ban0hxb7mlmpmhlrv/" target="_blank" rel="noopener noreferrer" aria-label="Instagram @ban0hxb7mlmpmhlrv (se abre en una pestaña nueva)"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="0.6" fill="currentColor"/></svg><span>@ban0hxb7mlmpmhlrv</span></a></li>
          </ul>
        </div>

        <div class="footer-bottom">
          <p>© 2026 KivoLink. Todos los derechos reservados.</p>
          <p>Tecnología inclusiva de bajo costo, hecha con la comunidad.</p>
        </div>
      </div>
    </footer>
  </div>

  <audio id="bg-music" src="${pageContext.request.contextPath}/assets/audio/roxbury.mp3" loop preload="none"></audio>

  <script src="${pageContext.request.contextPath}/js/core.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/fx.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/effects.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/notifications.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/register.js" defer></script>
  <script>
    // Guarda el apodo elegido durante el registro vinculado al @usuario único
    document.addEventListener('DOMContentLoaded', function () {
      const form = document.getElementById('register-form');
      const userInput = document.getElementById('register-username');
      const nickInput = document.getElementById('register-nickname');
      if (!form || !userInput || !nickInput) return;

      // Normaliza el @usuario a minúsculas y sin espacios mientras escribe
      userInput.addEventListener('input', function () {
        userInput.value = userInput.value.replace(/\s+/g, '').toLowerCase();
      });

      form.addEventListener('submit', function () {
        const username = userInput.value.trim().toLowerCase();
        const nickname = nickInput.value.trim();
        if (username && nickname) {
          try {
            localStorage.setItem('kivolink_nickname_' + username, nickname);
          } catch (e) {}
        }
      });
    });
  </script>
</body>
</html>