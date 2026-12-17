<% if (session == null || session.getAttribute("usuarioLogueado") == null) { response.sendRedirect(request.getContextPath() + "/vistas/login.jsp"); return; } %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.app.conexionBD" %>
<%
    String usuarioLogueado = (String) session.getAttribute("usuarioLogueado");
    String emailLogueado = (String) session.getAttribute("emailLogueado");

    if (usuarioLogueado == null) {
        response.sendRedirect(request.getContextPath() + "/vistas/login.jsp");
        return;
    }

    String inicialUsuario = !usuarioLogueado.isEmpty()
            ? usuarioLogueado.substring(0, 1).toUpperCase()
            : "?";

    String generoDB = "";
    String fechaNacDB = "";
    String provinciaDB = "";
    long diasRestantesUser = 0;

    try (Connection conn = conexionBD.obtenerConexion();
         PreparedStatement stmt = conn.prepareStatement(
             "SELECT genero, fecha_nac, direccion, mail, ultimo_cambio_user FROM usuario WHERE nombre = ?")) {
        stmt.setString(1, usuarioLogueado);
        try (ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) {
                if (rs.getString("genero") != null) generoDB = rs.getString("genero");
                if (rs.getString("fecha_nac") != null) fechaNacDB = rs.getString("fecha_nac");
                if (rs.getString("direccion") != null) provinciaDB = rs.getString("direccion");
                if (emailLogueado == null && rs.getString("mail") != null) {
                    emailLogueado = rs.getString("mail");
                }
                Timestamp ultimoCambio = rs.getTimestamp("ultimo_cambio_user");
                if (ultimoCambio != null) {
                    long sieteDiasMs = 7L * 24 * 60 * 60 * 1000;
                    long diff = sieteDiasMs - (System.currentTimeMillis() - ultimoCambio.getTime());
                    if (diff > 0) {
                        diasRestantesUser = (long) Math.ceil(diff / (1000.0 * 60 * 60 * 24));
                    }
                }
            }
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

    java.time.LocalDate hoy = java.time.LocalDate.now();
    String fechaMax10Anios = hoy.minusYears(10).toString();
    String fechaMin120Anios = hoy.minusYears(120).toString();

    String actualizado = request.getParameter("actualizado");
    String errorPerfil = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Mi Perfil — KivoLink</title>
  <meta name="description" content="Consulta y edita los datos de tu perfil de KivoLink." />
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

  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/base.css" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/forms.css" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/estilos/dashboard.css" />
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
      <a href="${pageContext.request.contextPath}/vistas/dashboard.jsp" id="sidebar-avatar-box" class="sidebar-avatar" aria-label="Ver mi perfil">
        <span id="sidebar-avatar" aria-hidden="true"><%= inicialUsuario %></span>
        <i class="status-dot" aria-hidden="true"></i>
      </a>
      <div class="sidebar-user">
        <p id="sidebar-name" class="sidebar-name"><%= usuarioLogueado %></p>
        <p id="sidebar-status" class="sidebar-status" title="<%= emailLogueado != null ? emailLogueado : "" %>">@<%= usuarioLogueado %></p>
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

    <main id="main-content" class="container" style="padding-top: 32px; padding-bottom: 48px;">
      <a class="btn-back" href="${pageContext.request.contextPath}/index.jsp" style="display: inline-block; margin-bottom: 20px;">← Volver al Inicio</a>

      <div class="profile-card anim-load">
        <div class="profile-grid">
          <aside class="profile-sidebar" aria-label="Resumen de cuenta">
            <div class="avatar-ring">
              <div class="avatar-preview" id="avatar-preview"><%= inicialUsuario %></div>
              <input type="file" id="avatar-input" accept="image/*" hidden />
              <label for="avatar-input" class="btn-upload-photo" aria-label="Cambiar foto de perfil" title="Cambiar foto">📷</label>
            </div>

            <h1 class="profile-name" id="profile-name"><%= usuarioLogueado %></h1>
            <p id="profile-handle" style="font-size: 13px; color: var(--color-text-secondary); margin: 2px 0;">@<%= usuarioLogueado %></p>
            <p class="profile-email" id="profile-email"><%= emailLogueado != null ? emailLogueado : "" %></p>

            <div class="badge-stack">
              <span class="badge badge-plan">Comunidad KivoLink</span>
              <span class="badge badge-status">● Cuenta activa</span>
            </div>

            <div class="telemetry-box" id="telemetry-box" aria-label="Estado del dispositivo">
              <p class="telemetry-title">Resumen</p>
              <dl class="telemetry-list">
                <div class="telemetry-row">
                  <dt>Provincia</dt>
                  <dd class="telemetry-value" id="stat-province"><%= !provinciaDB.isEmpty() ? provinciaDB : "—" %></dd>
                </div>
                <div class="telemetry-row">
                  <dt>Género</dt>
                  <dd class="telemetry-value" id="stat-gender"><%= !generoDB.isEmpty() ? generoDB : "—" %></dd>
                </div>
                <div class="telemetry-row">
                  <dt>Guante ESP32</dt>
                  <dd class="telemetry-value" style="color: #888888;">No listo</dd>
                </div>
              </dl>
            </div>
          </aside>

          <section class="profile-content" aria-labelledby="profile-form-title">
            <div class="form-header" style="margin-bottom: 24px;">
              <h2 id="profile-form-title">Datos de mi Perfil</h2>
              <p>Consulta y actualiza tu información personal</p>
            </div>

            <% if ("exito".equals(actualizado)) { %>
              <p style="color: #00e5a0; font-weight: 500; margin-bottom: 15px;">
                ¡Tus datos fueron actualizados correctamente!
              </p>
            <% } else if ("usuario_duplicado".equals(errorPerfil) || "usuario_parecido".equals(errorPerfil)) { %>
              <p style="color: #ff5c77; font-weight: 500; margin-bottom: 15px;">
                Ese nombre de usuario ya existe o es demasiado parecido a otro registrado. Elegí uno diferente.
              </p>
            <% } else if ("cooldown_7_dias".equals(errorPerfil)) { %>
              <p style="color: #ff5c77; font-weight: 500; margin-bottom: 15px;">
                Todavía no podés cambiar tu @usuario. Debés esperar 7 días entre cambios.
              </p>
            <% } else if ("usuario_invalido".equals(errorPerfil)) { %>
              <p style="color: #ff5c77; font-weight: 500; margin-bottom: 15px;">
                El @usuario solo puede tener letras minúsculas, números, puntos o guiones bajos (mínimo 3 caracteres).
              </p>
            <% } else if ("mail_duplicado".equals(errorPerfil)) { %>
              <p style="color: #ff5c77; font-weight: 500; margin-bottom: 15px;">
                Ese correo electrónico ya está registrado en otra cuenta.
              </p>
            <% } else if ("edad_minima".equals(errorPerfil)) { %>
              <p style="color: #ff5c77; font-weight: 500; margin-bottom: 15px;">
                Debés tener al menos 10 años para usar KivoLink.
              </p>
            <% } else if ("bd".equals(errorPerfil)) { %>
              <p style="color: #ff5c77; font-weight: 500; margin-bottom: 15px;">
                Error al guardar los cambios en la base de datos.
              </p>
            <% } %>

            <form id="profile-form" class="form" aria-describedby="profile-form-title" action="${pageContext.request.contextPath}/actualizarPerfil" method="POST">
              <div class="form-row">
                <div class="form-group">
                  <label for="profile-username">Usuario único (@user)</label>
                  <input type="text"
                         id="profile-username"
                         name="usuario"
                         value="<%= usuarioLogueado %>"
                         data-original="<%= usuarioLogueado %>"
                         pattern="[a-z0-9._]{3,30}"
                         minlength="3"
                         maxlength="30"
                         <%= diasRestantesUser > 0 ? "readonly style=\"opacity:0.65;cursor:not-allowed;\"" : "" %>
                         required />
                  <span style="display:block; margin-top:4px; font-size:0.8rem; opacity:0.75;">
                    <% if (diasRestantesUser > 0) { %>
                      Podrás volver a cambiar tu @usuario en <strong><%= diasRestantesUser %> <%= diasRestantesUser == 1 ? "día" : "días" %></strong>.
                    <% } else { %>
                      Si lo modificás, no podrás volver a cambiarlo por 7 días.
                    <% } %>
                  </span>
                </div>
                <div class="form-group">
                  <label for="profile-nickname">Apodo (visible para todos)</label>
                  <input type="text" id="profile-nickname" name="apodo" placeholder="Ej: Franco 🐶" maxlength="30" autocomplete="nickname" />
                </div>
              </div>

              <div class="form-group">
                <label for="profile-email-input">Correo Electrónico</label>
                <input type="email" id="profile-email-input" name="email" value="<%= emailLogueado != null ? emailLogueado : "" %>" maxlength="254" required />
              </div>

              <div class="form-row">
                <div class="form-group">
                  <label for="profile-birth">Fecha de Nacimiento</label>
                  <input type="date"
                         id="profile-birth"
                         name="FechaNacimiento"
                         value="<%= fechaNacDB %>"
                         min="<%= fechaMin120Anios %>"
                         max="<%= fechaMax10Anios %>"
                         required />
                </div>
                <div class="form-group">
                  <label for="profile-gender">Género</label>
                  <select id="profile-gender" name="genero" required>
                    <option value="" disabled <%= generoDB.isEmpty() ? "selected" : "" %>>Selecciona una opción</option>
                    <option value="Masculino" <%= "Masculino".equals(generoDB) ? "selected" : "" %>>Masculino</option>
                    <option value="Femenino" <%= "Femenino".equals(generoDB) ? "selected" : "" %>>Femenino</option>
                    <option value="No binario" <%= "No binario".equals(generoDB) ? "selected" : "" %>>No binario</option>
                    <option value="Prefiero no decir" <%= "Prefiero no decir".equals(generoDB) ? "selected" : "" %>>Prefiero no decir</option>
                  </select>
                </div>
              </div>

              <div class="form-group">
                <label for="profile-province">Provincia / Región</label>
                <select id="profile-province" name="provincia" required>
                  <option value="" disabled <%= provinciaDB.isEmpty() ? "selected" : "" %>>Selecciona tu provincia</option>
                  <option value="Buenos Aires" <%= "Buenos Aires".equals(provinciaDB) ? "selected" : "" %>>Buenos Aires</option>
                  <option value="CABA" <%= "CABA".equals(provinciaDB) ? "selected" : "" %>>Ciudad Autónoma de Buenos Aires</option>
                  <option value="Catamarca" <%= "Catamarca".equals(provinciaDB) ? "selected" : "" %>>Catamarca</option>
                  <option value="Chaco" <%= "Chaco".equals(provinciaDB) ? "selected" : "" %>>Chaco</option>
                  <option value="Chubut" <%= "Chubut".equals(provinciaDB) ? "selected" : "" %>>Chubut</option>
                  <option value="Córdoba" <%= "Córdoba".equals(provinciaDB) ? "selected" : "" %>>Córdoba</option>
                  <option value="Corrientes" <%= "Corrientes".equals(provinciaDB) ? "selected" : "" %>>Corrientes</option>
                  <option value="Entre Ríos" <%= "Entre Ríos".equals(provinciaDB) ? "selected" : "" %>>Entre Ríos</option>
                  <option value="Formosa" <%= "Formosa".equals(provinciaDB) ? "selected" : "" %>>Formosa</option>
                  <option value="Jujuy" <%= "Jujuy".equals(provinciaDB) ? "selected" : "" %>>Jujuy</option>
                  <option value="La Pampa" <%= "La Pampa".equals(provinciaDB) ? "selected" : "" %>>La Pampa</option>
                  <option value="La Rioja" <%= "La Rioja".equals(provinciaDB) ? "selected" : "" %>>La Rioja</option>
                  <option value="Mendoza" <%= "Mendoza".equals(provinciaDB) ? "selected" : "" %>>Mendoza</option>
                  <option value="Misiones" <%= "Misiones".equals(provinciaDB) ? "selected" : "" %>>Misiones</option>
                  <option value="Neuquén" <%= "Neuquén".equals(provinciaDB) ? "selected" : "" %>>Neuquén</option>
                  <option value="Río Negro" <%= "Río Negro".equals(provinciaDB) ? "selected" : "" %>>Río Negro</option>
                  <option value="Salta" <%= "Salta".equals(provinciaDB) ? "selected" : "" %>>Salta</option>
                  <option value="San Juan" <%= "San Juan".equals(provinciaDB) ? "selected" : "" %>>San Juan</option>
                  <option value="San Luis" <%= "San Luis".equals(provinciaDB) ? "selected" : "" %>>San Luis</option>
                  <option value="Santa Cruz" <%= "Santa Cruz".equals(provinciaDB) ? "selected" : "" %>>Santa Cruz</option>
                  <option value="Santa Fe" <%= "Santa Fe".equals(provinciaDB) ? "selected" : "" %>>Santa Fe</option>
                  <option value="Santiago del Estero" <%= "Santiago del Estero".equals(provinciaDB) ? "selected" : "" %>>Santiago del Estero</option>
                  <option value="Tierra del Fuego" <%= "Tierra del Fuego".equals(provinciaDB) ? "selected" : "" %>>Tierra del Fuego</option>
                  <option value="Tucumán" <%= "Tucumán".equals(provinciaDB) ? "selected" : "" %>>Tucumán</option>
                </select>
              </div>

              <button type="submit" id="save-profile" class="btn-submit">Guardar Cambios</button>
            </form>

            <div class="divider"></div>

            <div class="danger-zone">
              <h3 class="danger-title">Sesión de Cuenta</h3>
              <p class="danger-description">Cierra tu sesión actual de forma segura en este dispositivo.</p>
              <div class="account-actions">
                <a href="${pageContext.request.contextPath}/logout" id="logout-btn" class="btn-logout" style="text-decoration: none;">Cerrar Sesión</a>
              </div>
            </div>
          </section>
        </div>
      </div>
    </main>

    <!-- Modal de Recorte Circular de Avatar -->
    <div id="avatar-crop-modal" class="crop-modal-backdrop" role="dialog" aria-modal="true" aria-hidden="true" aria-labelledby="crop-modal-title">
      <div class="crop-modal-card">
        <h3 id="crop-modal-title" class="crop-modal-title">Ajustar foto de perfil</h3>
        <p class="crop-modal-subtitle">Arrastrá y hacé zoom para encuadrar tu imagen</p>
        <div id="crop-stage" class="crop-stage">
          <canvas id="crop-canvas" width="260" height="260"></canvas>
        </div>
        <div class="crop-zoom-bar">
          <button type="button" id="crop-zoom-out" class="crop-zoom-btn" aria-label="Alejar">−</button>
          <input type="range" id="crop-zoom" class="crop-zoom-slider" min="1" max="3" step="0.01" value="1" aria-label="Zoom" />
          <button type="button" id="crop-zoom-in" class="crop-zoom-btn" aria-label="Acercar">+</button>
        </div>
        <div class="crop-modal-actions">
          <button type="button" id="crop-cancel" class="btn-logout">Cancelar</button>
          <button type="button" id="crop-save" class="btn-submit" style="margin: 0;">Guardar foto</button>
        </div>
      </div>
    </div>

    <!-- Modal de Confirmación 7 días -->
    <div id="confirm-7d-modal" class="modal-backdrop" role="dialog" aria-modal="true" aria-labelledby="confirm-7d-title">
      <div class="modal-card">
        <div class="modal-icon">⏳</div>
        <h3 id="confirm-7d-title" class="modal-title">¿Estás seguro de cambiar tu @usuario?</h3>
        <p id="confirm-7d-desc" class="modal-description">
          Una vez confirmado, <strong>no vas a poder volver a cambiarlo dentro de 7 días</strong>.
        </p>
        <div class="modal-actions">
          <button type="button" id="btn-7d-cancel" class="btn-logout">Cancelar</button>
          <button type="button" id="btn-7d-confirm" class="btn-submit" style="width: auto; margin: 0;">Sí, cambiar</button>
        </div>
      </div>
    </div>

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

  <script src="${pageContext.request.contextPath}/js/core.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/fx.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/effects.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/notifications.js" defer></script>
  <script src="${pageContext.request.contextPath}/js/dashboard.js" defer></script>
  <script>
    document.addEventListener('DOMContentLoaded', function () {
      const u = window.KIVOLINK_USER || {};
      if (!u.name) return;

      const oldKey = 'kivolink_nickname_' + u.name.toLowerCase();
      const savedNick = (localStorage.getItem(oldKey) || '').trim();

      const userInput = document.getElementById('profile-username');
      const nickInput = document.getElementById('profile-nickname');
      const profileNameEl = document.getElementById('profile-name');
      const profileHandleEl = document.getElementById('profile-handle');
      const sidebarNameEl = document.getElementById('sidebar-name');

      function applyNickUI(nick) {
        const display = nick || u.name;
        if (profileNameEl) profileNameEl.textContent = display;
        if (sidebarNameEl) sidebarNameEl.textContent = display;
      }

      if (userInput) {
        userInput.addEventListener('input', function () {
          userInput.value = userInput.value.replace(/\s+/g, '').toLowerCase();
          if (profileHandleEl) profileHandleEl.textContent = '@' + (userInput.value || u.name);
        });
      }

      if (nickInput) {
        nickInput.value = savedNick;
        nickInput.addEventListener('input', function () {
          applyNickUI(nickInput.value.trim());
        });
      }
      applyNickUI(savedNick);

      const modal = document.getElementById('confirm-7d-modal');
      const modalTitle = document.getElementById('confirm-7d-title');
      const btnCancel = document.getElementById('btn-7d-cancel');
      const btnConfirm = document.getElementById('btn-7d-confirm');

      function show7DayConfirmModal(newUsername) {
        return new Promise(function (resolve) {
          if (modalTitle) {
            modalTitle.textContent = '¿Estás seguro de cambiar tu @usuario a @' + newUsername + '?';
          }
          modal.classList.add('active');

          function cleanup(res) {
            modal.classList.remove('active');
            btnCancel.removeEventListener('click', onCancel);
            btnConfirm.removeEventListener('click', onConfirm);
            modal.removeEventListener('click', onBackdrop);
            resolve(res);
          }

          function onCancel() { cleanup(false); }
          function onConfirm() { cleanup(true); }
          function onBackdrop(ev) { if (ev.target === modal) cleanup(false); }

          btnCancel.addEventListener('click', onCancel);
          btnConfirm.addEventListener('click', onConfirm);
          modal.addEventListener('click', onBackdrop);
        });
      }

      const form = document.getElementById('profile-form');
      if (!form) return;

      let confirmedSubmit = false;
      form.addEventListener('submit', async function (ev) {
        const originalUser = (userInput && userInput.dataset.original ? userInput.dataset.original : u.name).trim().toLowerCase();
        const newUser = (userInput ? userInput.value : originalUser).trim().toLowerCase();
        const nickVal = nickInput ? nickInput.value.trim() : '';

        if (newUser !== originalUser && !confirmedSubmit) {
          ev.preventDefault();
          const ok = await show7DayConfirmModal(newUser);
          if (!ok) return;
          confirmedSubmit = true;
        }

        const targetKey = 'kivolink_nickname_' + newUser;
        if (nickVal) {
          localStorage.setItem(targetKey, nickVal);
        } else {
          localStorage.removeItem(targetKey);
        }

        if (newUser !== originalUser) {
          localStorage.removeItem(oldKey);
        }

        if (confirmedSubmit) form.submit();
      });
    });
  </script>
</body>
</html>