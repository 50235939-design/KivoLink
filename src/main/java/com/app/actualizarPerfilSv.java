package com.app;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/actualizarPerfil")
public class actualizarPerfilSv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuarioLogueado") == null) {
            response.sendRedirect(request.getContextPath() + "/vistas/login.jsp?error=no_autorizado");
            return;
        }

        String usuarioActual = (String) session.getAttribute("usuarioLogueado");

        // Parámetros enviados desde dashboard.jsp
        String nuevoUsuario = request.getParameter("usuario");
        String nuevoEmail = request.getParameter("email");
        String genero = Seguridad.limpiarTexto(request.getParameter("genero"));
        String fechaNac = request.getParameter("FechaNacimiento");
        String provincia = Seguridad.limpiarTexto(request.getParameter("provincia"));

        nuevoUsuario = (nuevoUsuario != null && !nuevoUsuario.trim().isEmpty())
                ? nuevoUsuario.trim().toLowerCase()
                : usuarioActual;
        if (nuevoEmail != null) nuevoEmail = nuevoEmail.trim();
        if (fechaNac != null) fechaNac = fechaNac.trim();

        // Validar rango de edad (mínimo 10 años, máximo 120 años)
        if (fechaNac == null || fechaNac.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=edad_minima");
            return;
        }
        try {
            LocalDate fechaParsed = LocalDate.parse(fechaNac);
            LocalDate hoy = LocalDate.now();
            if (fechaParsed.isAfter(hoy.minusYears(10)) || fechaParsed.isBefore(hoy.minusYears(120))) {
                response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=edad_minima");
                return;
            }
        } catch (DateTimeParseException e) {
            response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=edad_minima");
            return;
        }

        boolean quiereCambiarUser = !nuevoUsuario.equalsIgnoreCase(usuarioActual);

        try (Connection conn = conexionBD.obtenerConexion()) {

            // 1. Si quiere cambiar su @usuario, validar formato, plazo de 7 días y similitud
            if (quiereCambiarUser) {
                if (!nuevoUsuario.matches("^[a-z0-9._]{3,30}$")) {
                    response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=usuario_invalido");
                    return;
                }

                // Verificar que hayan pasado al menos 7 días desde el último cambio
                String cooldownSql = "SELECT ultimo_cambio_user FROM usuario WHERE nombre = ?";
                try (PreparedStatement cooldownStmt = conn.prepareStatement(cooldownSql)) {
                    cooldownStmt.setString(1, usuarioActual);
                    try (ResultSet rs = cooldownStmt.executeQuery()) {
                        if (rs.next()) {
                            Timestamp ultimoCambio = rs.getTimestamp("ultimo_cambio_user");
                            if (ultimoCambio != null) {
                                long sieteDiasMs = 7L * 24 * 60 * 60 * 1000;
                                if (System.currentTimeMillis() - ultimoCambio.getTime() < sieteDiasMs) {
                                    response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=cooldown_7_dias");
                                    return;
                                }
                            }
                        }
                    }
                }

                // Verificar que no exista ni sea parecido a otro usuario registrado
                String normalizadoNuevo = nuevoUsuario.replace(".", "").replace("_", "");
                String similarSql = "SELECT nombre FROM usuario WHERE LOWER(nombre) <> LOWER(?) AND ("
                        + "LOWER(nombre) = ? OR "
                        + "REPLACE(REPLACE(LOWER(nombre), '.', ''), '_', '') = ? OR "
                        + "LOWER(nombre) LIKE ? OR "
                        + "? LIKE CONCAT('%', LOWER(nombre), '%'))";

                try (PreparedStatement similarStmt = conn.prepareStatement(similarSql)) {
                    similarStmt.setString(1, usuarioActual);
                    similarStmt.setString(2, nuevoUsuario);
                    similarStmt.setString(3, normalizadoNuevo);
                    similarStmt.setString(4, "%" + nuevoUsuario + "%");
                    similarStmt.setString(5, nuevoUsuario);

                    try (ResultSet rs = similarStmt.executeQuery()) {
                        if (rs.next()) {
                            response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=usuario_parecido");
                            return;
                        }
                    }
                }
            }

            // 2. Verificar que el correo no pertenezca a OTRO usuario
            String checkMailSql = "SELECT mail FROM usuario WHERE LOWER(mail) = LOWER(?) AND LOWER(nombre) <> LOWER(?)";
            try (PreparedStatement checkMailStmt = conn.prepareStatement(checkMailSql)) {
                checkMailStmt.setString(1, nuevoEmail);
                checkMailStmt.setString(2, usuarioActual);

                try (ResultSet rs = checkMailStmt.executeQuery()) {
                    if (rs.next()) {
                        response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=mail_duplicado");
                        return;
                    }
                }
            }

            // 3. Actualizar los datos en la base de datos
            if (quiereCambiarUser) {
                String updateSql = "UPDATE usuario SET nombre = ?, mail = ?, genero = ?, fecha_nac = ?, direccion = ?, ultimo_cambio_user = NOW() WHERE nombre = ?";
                try (PreparedStatement updateStmt = conn.prepareStatement(updateSql)) {
                    updateStmt.setString(1, nuevoUsuario);
                    updateStmt.setString(2, nuevoEmail);
                    updateStmt.setString(3, genero);
                    updateStmt.setString(4, fechaNac);
                    updateStmt.setString(5, provincia);
                    updateStmt.setString(6, usuarioActual);
                    updateStmt.executeUpdate();
                }
            } else {
                String updateSql = "UPDATE usuario SET mail = ?, genero = ?, fecha_nac = ?, direccion = ? WHERE nombre = ?";
                try (PreparedStatement updateStmt = conn.prepareStatement(updateSql)) {
                    updateStmt.setString(1, nuevoEmail);
                    updateStmt.setString(2, genero);
                    updateStmt.setString(3, fechaNac);
                    updateStmt.setString(4, provincia);
                    updateStmt.setString(5, usuarioActual);
                    updateStmt.executeUpdate();
                }
            }

            // 4. Actualizar los datos guardados en la sesión HTTP
            session.setAttribute("usuarioLogueado", quiereCambiarUser ? nuevoUsuario : usuarioActual);
            session.setAttribute("emailLogueado", nuevoEmail);

            response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?actualizado=exito");

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=bd");
        }
    }
}