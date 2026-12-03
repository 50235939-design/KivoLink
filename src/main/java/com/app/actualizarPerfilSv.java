package com.app;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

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
        String genero = request.getParameter("genero");
        String fechaNac = request.getParameter("FechaNacimiento");
        String provincia = request.getParameter("provincia");

        if (nuevoUsuario != null) nuevoUsuario = nuevoUsuario.trim();
        if (nuevoEmail != null) nuevoEmail = nuevoEmail.trim();
        if (fechaNac != null && fechaNac.isEmpty()) fechaNac = null;

        try (Connection conn = conexionBD.obtenerConexion()) {
            
            // 1. Verificar que el nuevo nombre o correo no pertenezcan a OTRO usuario
            String checkSql = "SELECT nombre, mail FROM usuario WHERE (nombre = ? OR mail = ?) AND nombre != ?";
            try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
                checkStmt.setString(1, nuevoUsuario);
                checkStmt.setString(2, nuevoEmail);
                checkStmt.setString(3, usuarioActual);

                try (ResultSet rs = checkStmt.executeQuery()) {
                    if (rs.next()) {
                        String nombreExistente = rs.getString("nombre");
                        String mailExistente = rs.getString("mail");

                        if (nuevoUsuario != null && nuevoUsuario.equalsIgnoreCase(nombreExistente)) {
                            response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=usuario_duplicado");
                            return;
                        }
                        if (nuevoEmail != null && nuevoEmail.equalsIgnoreCase(mailExistente)) {
                            response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=mail_duplicado");
                            return;
                        }
                    }
                }
            }

            // 2. Actualizar los datos en la base de datos
            String updateSql = "UPDATE usuario SET nombre = ?, mail = ?, genero = ?, fecha_nac = ?, direccion = ? WHERE nombre = ?";
            try (PreparedStatement updateStmt = conn.prepareStatement(updateSql)) {
                updateStmt.setString(1, nuevoUsuario);
                updateStmt.setString(2, nuevoEmail);
                updateStmt.setString(3, genero);
                updateStmt.setString(4, fechaNac);
                updateStmt.setString(5, provincia);
                updateStmt.setString(6, usuarioActual);

                updateStmt.executeUpdate();
            }

            // 3. Actualizar los datos guardados en la sesión HTTP
            session.setAttribute("usuarioLogueado", nuevoUsuario);
            session.setAttribute("emailLogueado", nuevoEmail);

            response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?actualizado=exito");

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/vistas/dashboard.jsp?error=bd");
        }
    }
}