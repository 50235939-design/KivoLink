<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.app.conexionBD" %>
<%
    // Protección de vista: si no hay sesión activa, redirige al login
    String usuarioLogueado = (String) session.getAttribute("usuarioLogueado");
    String emailLogueado = (String) session.getAttribute("emailLogueado");

    if (usuarioLogueado == null) {
        response.sendRedirect(request.getContextPath() + "/vistas/login.jsp?error=no_autorizado");
        return;
    }

    String inicialUsuario = !usuarioLogueado.isEmpty()
            ? usuarioLogueado.substring(0, 1).toUpperCase()
            : "U";

    // Variables para precargar los datos desde MySQL
    String generoDB = "";
    String fechaNacDB = "";
    String provinciaDB = "";

    try (Connection conn = conexionBD.obtenerConexion();
         PreparedStatement stmt = conn.prepareStatement("SELECT genero, fecha_nac, direccion, mail FROM usuario WHERE nombre = ?")) {
        stmt.setString(1, usuarioLogueado);
        try (ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) {
                if (rs.getString("genero") != null) generoDB = rs.getString("genero");
                if (rs.getString("fecha_nac") != null) fechaNacDB = rs.getString("fecha_nac");
                if (rs.getString("direccion") != null) provinciaDB = rs.getString("direccion");
                if (emailLogueado == null && rs.getString("mail") != null) {
                    emailLogueado = rs.getString("mail");
                }
            }
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

    // Parámetros de estado al volver de actualizarPerfilSv
    String actualizado = request.getParameter("actualizado");
    String errorPerfil = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Mi Perfil — KivoLink</title>
  <meta name="description" content="Panel de usuario de KivoLink." />
  <meta name="robots" content="noindex" />
  <meta name="theme-color" content="#090b0f" />
  <link rel="icon" href="${pageContext.request.contextPath}/images/logo.png" />

  <script>
    window.KIVOLINK_CONTEXT = "${pageContext.request.contextPath}";
    window.KIVOLINK_USER = {
      name: '<%= usuarioLogueado.replace("'", "\\'") %>',
      email: '<%= emailLogueado != null ? emailLogueado.replace("'", "\\'") : "" %>'
    };
  </script>
  <script>try{if(localStorage.getItem('kivolink_theme')!=='light')document.documentElement.classList.add('dark-mode')}catch(e){document.documentElement.classList.add('dark-mode')}try{if(sessionStorage.getItem('kv_curtain'))document.documentElement.classList.add('curtain-cover')}catch(e){}try{var p=JSON.parse(localStorage.getItem('kivolink_prefs')||'{}');if(p.largeText)document.documentElement.classList.add('pref-large-text');if(p.highContrast)document.documentElement.classList.add('pref-contrast');if(p.calm)document.documentElement.classList.add('pref-calm');if(p.accent&&p.accent!=='neon')document.documentElement.setAttribute('data-accent',p.accent)}catch(e){}document.documentElement.classList.add('js')</script>

  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;500;600;700&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet" />

  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/base.css?v=3" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/forms.css?v=3" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/dashboard.css?v=3" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/fx.css?v=3" />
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
      <a href="${pageContext.request.contextPath}/vistas/dashboard.jsp" id="sidebar-avatar-box" class="sidebar-avatar" aria-label="Ver mi perfil">
        <span id="sidebar-avatar" aria-hidden="true"><%= inicialUsuario %></span>
        <i class="status-dot" aria-hidden="true"></i>
      </a>
      <div class="sidebar-user">
        <p id="sidebar-name" class="sidebar-name"><%= usuarioLogueado %></p>
        <p id="sidebar-status" class="sidebar-status" title="<%= emailLogueado != null ? emailLogueado : "" %>">Conectado</p>
      </div>
    </section>

    <div id="sidebar-guest" class="sidebar-guest" hidden>
      <a class="btn-primary" href="${pageContext.request.contextPath}/vistas/login.jsp">Iniciar sesión</a>
      <a class="btn-outline" href="${pageContext.request.contextPath}/vistas/register.jsp">Crear cuenta</a>
    </div>

    <nav aria-label="Secciones de la plataforma">
      <p class="sidebar-group-title">Plataforma</p>
      <ul class="sidebar-list">
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/index.jsp" data-page="index.jsp"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M3 11l9-8 9 8v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1z"/></svg><span>Inicio</span></a></li>
        <li><button type="button" id="sidebar-notif" class="sidebar-link"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9M10.3 21a1.9 1.9 0 0 0 3.4 0"/></svg><span>Notificaciones</span><span id="sidebar-notif-count" class="sidebar-count" hidden>0</span></button></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/posts.jsp" data-page="posts.jsp" data-requires-auth><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M4 4h16v12H8l-4 4z"/><path d="M8 9h8M8 12h5"/></svg><span>Publicaciones</span></a></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/device.jsp" data-page="device.jsp" data-requires-auth><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="6" y="6" width="12" height="12" rx="2"/><path d="M9 2v4M15 2v4M9 18v4M15 18v4M2 9h4M2 15h4M18 9h4M18 15h4"/></svg><span>Mi Dispositivo (ESP32)</span><span class="dev-badge sidebar-badge">En desarrollo</span></a></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/chat.jsp" data-page="chat.jsp" data-requires-auth><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M21 12a8 8 0 0 1-11.6 7.1L3 21l1.9-5.4A8 8 0 1 1 21 12z"/></svg><span>Chat Comunitario</span></a></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/help.jsp" data-page="help.jsp"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><circle cx="12" cy="12" r="10"/><path d="M9.5 9a2.5 2.5 0 1 1 3.5 2.3c-.7.4-1 1-1 1.7M12 17h.01"/></svg><span>Centro de Ayuda</span></a></li>
        <li><a class="sidebar-link" href="${pageContext.request.contextPath}/vistas/settings.jsp" data-page="settings.jsp" data-requires-auth><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M4 6h8M16 6h4M4 12h4M12 12h8M4 18h10M18 18h2"/><circle cx="14" cy="6" r="2"/><circle cx="10" cy="12" r="2"/><circle cx="16" cy="18" r="2"/></svg><span>Configuración de Cuenta</span></a></li>
      </ul>
    </nav>

    <div class="sidebar-footer">
      <a href="${pageContext.request.contextPath}/logout" id="sidebar-logout" class="sidebar-link sidebar-logout">
        <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4M16 17l5-5-5-5M21 12H9"/></svg>
        <span>Cerrar Sesión</span>
      </a>
    </div>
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

        <div id="notif-wrap" class="notif-wrap">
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
          <a href="${pageContext.request.contextPath}/vistas/dashboard.jsp"
             class="nav-link"
             style="color: #888888;"
             title="<%= emailLogueado != null ? emailLogueado : usuarioLogueado %>">
            👤 <%= usuarioLogueado %>
          </a>
        </div>

        <button id="theme-toggle" class="btn-theme" type="button" aria-pressed="false" aria-label="Cambiar a modo claro">☀️</button>
      </nav>
    </header>

    <main id="main-content">
      <h1 class="visually-hidden">Mi perfil</h1>
      <a class="btn-back" href="${pageContext.request.contextPath}/index.jsp">← Volver al Inicio</a>

      <div class="profile-card anim-load">
        <div class="profile-grid">

          <aside class="profile-sidebar" aria-label="Resumen de la cuenta">
            <div class="avatar-ring">
              <div id="avatar-preview" class="avatar-preview" role="img" aria-label="Foto de perfil"><%= inicialUsuario %></div>
              <label for="avatar-input" class="btn-upload-photo" title="Cambiar foto de perfil">
                <span aria-hidden="true">📷</span>
                <span class="visually-hidden">Cambiar foto de perfil</span>
              </label>
              <input type="file" id="avatar-input" name="avatar" class="visually-hidden" accept="image/*" />
            </div>

            <h2 id="profile-name" class="profile-name"><%= usuarioLogueado %></h2>
            <p id="profile-email" class="profile-email"><%= emailLogueado != null ? emailLogueado : "sin_correo@kivolink.com" %></p>

            <div class="badge-stack">
              <span class="badge badge-status"><span aria-hidden="true">●</span> Cuenta activa</span>
            </div>

            <section id="telemetry-box" class="telemetry-box" aria-labelledby="telemetry-title" aria-live="polite" aria-busy="true">
              <h3 id="telemetry-title" class="telemetry-title" data-scramble>Estado del guante (EN DESARROLLO)</h3>
              <dl class="telemetry-list">
                <div class="telemetry-row"><dt>Batería:</dt><dd id="tel-battery">—</dd></div>
                <div class="telemetry-row"><dt>Rapidez:</dt><dd id="tel-speed">—</dd></div>
                <div class="telemetry-row"><dt>Sensores:</dt><dd id="tel-sensors">—</dd></div>
                <div class="telemetry-row"><dt>Versión:</dt><dd id="tel-version">—</dd></div>
              </dl>
            </section>
          </aside>

          <section class="profile-content" aria-labelledby="profile-form-title">
            <div class="form-header">
              <h2 id="profile-form-title" class="glitch" data-scramble>Configuración del Perfil</h2>
              <p>Edita tus datos personales</p>
            </div>

            <% if ("exito".equals(actualizado)) { %>
              <p style="color: #00e5a0; font-weight: 500; margin-bottom: 15px;">
                ¡Tus datos fueron actualizados correctamente!
              </p>
            <% } else if ("usuario_duplicado".equals(errorPerfil)) { %>
              <p style="color: #ff5c77; font-weight: 500; margin-bottom: 15px;">
                Ese nombre de usuario ya está en uso por otra cuenta.
              </p>
            <% } else if ("mail_duplicado".equals(errorPerfil)) { %>
              <p style="color: #ff5c77; font-weight: 500; margin-bottom: 15px;">
                Ese correo electrónico ya está registrado en otra cuenta.
              </p>
            <% } else if ("bd".equals(errorPerfil)) { %>
              <p style="color: #ff5c77; font-weight: 500; margin-bottom: 15px;">
                Error al guardar los cambios en la base de datos.
              </p>
            <% } %>

            <form id="profile-form" class="form" aria-describedby="profile-form-title" action="${pageContext.request.contextPath}/actualizarPerfil" method="POST">
              <div class="form-row">
                <div class="form-group">
                  <label for="profile-username">Nombre de Usuario / Completo</label>
                  <input type="text" id="profile-username" name="usuario" value="<%= usuarioLogueado %>" autocomplete="name" minlength="3" maxlength="60" aria-required="true" required />
                </div>
                <div class="form-group">
                  <label for="profile-email-input">Correo Electrónico</label>
                  <input type="email" id="profile-email-input" name="email" value="<%= emailLogueado != null ? emailLogueado : "" %>" autocomplete="email" maxlength="254" aria-required="true" required />
                </div>
              </div>

              <div class="form-row">
                <div class="form-group">
                  <label for="profile-phone">Teléfono / WhatsApp</label>
                  <input type="tel" id="profile-phone" name="phone" placeholder="+54 9 11 0000-0000" autocomplete="tel" maxlength="20" />
                </div>
                <div class="form-group">
                  <label for="profile-gender">Género</label>
                  <select id="profile-gender" name="genero">
                    <option value="" disabled <%= generoDB.isEmpty() ? "selected" : "" %>>Selecciona una opción</option>
                    <option value="Masculino" <%= "Masculino".equalsIgnoreCase(generoDB) ? "selected" : "" %>>Masculino</option>
                    <option value="Femenino" <%= "Femenino".equalsIgnoreCase(generoDB) ? "selected" : "" %>>Femenino</option>
                    <option value="No binario" <%= "No binario".equalsIgnoreCase(generoDB) ? "selected" : "" %>>No binario</option>
                    <option value="Otro" <%= "Otro".equalsIgnoreCase(generoDB) ? "selected" : "" %>>Otro</option>
                    <option value="Prefiero no decir" <%= "Prefiero no decir".equalsIgnoreCase(generoDB) ? "selected" : "" %>>Prefiero no decir</option>
                  </select>
                </div>
              </div>

              <div class="form-row">
                <div class="form-group">
                  <label for="profile-birth-date">Fecha de Nacimiento</label>
                  <input type="date" id="profile-birth-date" name="FechaNacimiento" value="<%= fechaNacDB %>" autocomplete="bday" />
                </div>
                <div class="form-group">
                  <label for="profile-province">Provincia / Región</label>
                  <select id="profile-province" name="provincia" autocomplete="address-level1">
                    <option value="" disabled <%= provinciaDB.isEmpty() ? "selected" : "" %>>Selecciona tu provincia</option>
                    <option value="Buenos Aires" <%= "Buenos Aires".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Buenos Aires</option>
                    <option value="CABA" <%= "CABA".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Ciudad Autónoma de Buenos Aires</option>
                    <option value="Catamarca" <%= "Catamarca".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Catamarca</option>
                    <option value="Chaco" <%= "Chaco".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Chaco</option>
                    <option value="Chubut" <%= "Chubut".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Chubut</option>
                    <option value="Córdoba" <%= "Córdoba".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Córdoba</option>
                    <option value="Corrientes" <%= "Corrientes".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Corrientes</option>
                    <option value="Entre Ríos" <%= "Entre Ríos".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Entre Ríos</option>
                    <option value="Formosa" <%= "Formosa".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Formosa</option>
                    <option value="Jujuy" <%= "Jujuy".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Jujuy</option>
                    <option value="La Pampa" <%= "La Pampa".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>La Pampa</option>
                    <option value="La Rioja" <%= "La Rioja".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>La Rioja</option>
                    <option value="Mendoza" <%= "Mendoza".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Mendoza</option>
                    <option value="Misiones" <%= "Misiones".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Misiones</option>
                    <option value="Neuquén" <%= "Neuquén".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Neuquén</option>
                    <option value="Río Negro" <%= "Río Negro".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Río Negro</option>
                    <option value="Salta" <%= "Salta".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Salta</option>
                    <option value="San Juan" <%= "San Juan".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>San Juan</option>
                    <option value="San Luis" <%= "San Luis".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>San Luis</option>
                    <option value="Santa Cruz" <%= "Santa Cruz".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Santa Cruz</option>
                    <option value="Santa Fe" <%= "Santa Fe".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Santa Fe</option>
                    <option value="Santiago del Estero" <%= "Santiago del Estero".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Santiago del Estero</option>
                    <option value="Tierra del Fuego" <%= "Tierra del Fuego".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Tierra del Fuego</option>
                    <option value="Tucumán" <%= "Tucumán".equalsIgnoreCase(provinciaDB) ? "selected" : "" %>>Tucumán</option>
                  </select>
                </div>
              </div>

              <div class="form-actions-end">
                <button type="submit" class="btn-primary">Guardar Cambios</button>
              </div>
            </form>

            <div class="divider"></div>

            <section class="danger-zone" aria-labelledby="danger-title">
              <h3 id="danger-title" class="danger-title">Gestión de Sesión y Cuenta</h3>
              <p class="danger-description">Puedes cerrar la sesión en este dispositivo o eliminar la cuenta de forma permanente.</p>
              <div class="account-actions">
                <a href="${pageContext.request.contextPath}/logout"
                   id="btn-logout-real"
                   class="btn-logout"
                   style="text-decoration: none; display: inline-flex; align-items: center; justify-content: center;">
                  <span aria-hidden="true">🚪</span> Cerrar Sesión
                </a>
                <a href="${pageContext.request.contextPath}/borrarCuenta"
                   id="btn-delete-real"
                   class="btn-danger"
                   style="text-decoration: none; display: inline-flex; align-items: center; justify-content: center;"
                   onclick="return confirm('¿Estás seguro de que deseas eliminar tu cuenta permanentemente? Se borrarán todos tus datos de la base de datos.');">
                  <span aria-hidden="true">⚠️</span> Eliminar Cuenta
                </a>
              </div>
            </section>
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
              <li><a class="social-link is-brand" href="https://www.instagram.com/kivolink.fatima/" target="_blank" rel="noopener noreferrer" aria-label="Instagram del proyecto KivoLink @kivolink.fatima (se abre en una pestaña nueva)"><svg viewBox="0 0 24 24" aria-hidden="true" focusable="false"><rect x="3" y="3" width="18" height="18" rx="5"/><circle cx="12" cy="12" r="4"/><circle cx="17.5" cy="6.5" r="0.6" fill="currentColor"/></svg><span>@kivolink.fatima</span></a></li>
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
              <li class="footer-note">Todos los derechos reservados — KivoLink</li>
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

  <!-- Ventana modal para encuadrar y recortar la foto de perfil -->
  <div id="avatar-crop-modal" class="crop-modal-backdrop" aria-hidden="true">
    <div class="crop-modal-card" role="dialog" aria-modal="true" aria-labelledby="crop-modal-title" aria-describedby="crop-modal-desc">
      <h2 id="crop-modal-title" class="crop-modal-title">Ajustar foto de perfil</h2>
      <p id="crop-modal-desc" class="crop-modal-subtitle">Arrastrá la imagen y usá el zoom para encuadrarla en el círculo</p>

      <div id="crop-stage" class="crop-stage">
        <canvas id="crop-canvas" width="260" height="260"></canvas>
      </div>

      <div class="crop-zoom-bar">
        <button type="button" id="crop-zoom-out" class="crop-zoom-btn" aria-label="Alejar imagen">−</button>
        <input type="range" id="crop-zoom" class="crop-zoom-slider" min="1" max="3" step="0.01" value="1" aria-label="Nivel de zoom" />
        <button type="button" id="crop-zoom-in" class="crop-zoom-btn" aria-label="Acercar imagen">+</button>
      </div>

      <div class="crop-modal-actions">
        <button type="button" id="crop-cancel" class="btn-outline">Cancelar</button>
        <button type="button" id="crop-save" class="btn-primary">Guardar</button>
      </div>
    </div>
  </div>

  <div id="confirm-modal" class="modal-backdrop">
    <div class="modal-card" role="dialog" aria-modal="true" aria-labelledby="modal-title" aria-describedby="modal-description">
      <div id="modal-icon" class="modal-icon" aria-hidden="true">⚠️</div>
      <h2 id="modal-title" class="modal-title">¿Confirmar acción?</h2>
      <p id="modal-description" class="modal-description"></p>
      <div class="modal-actions">
        <button type="button" id="modal-cancel" class="btn-outline">Cancelar</button>
        <button type="button" id="modal-confirm" class="btn-danger">Confirmar</button>
      </div>
    </div>
  </div>

  <audio id="bg-music" src="${pageContext.request.contextPath}/assets/audio/roxbury.mp3" loop preload="none"></audio>

  <script src="${pageContext.request.contextPath}/js/core.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/fx.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/effects.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/notifications.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/dashboard.js" defer></script>
</body>
</html>