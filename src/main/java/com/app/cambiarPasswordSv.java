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

@WebServlet("/cambiarPassword")
public class cambiarPasswordSv extends HttpServlet {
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
        String passwordActual = request.getParameter("current_password");
        String nuevaPassword = request.getParameter("new_password");
        String confirmarPassword = request.getParameter("confirm_password");

        if (nuevaPassword == null || nuevaPassword.length() < 8) {
            response.sendRedirect(request.getContextPath() + "/vistas/settings.jsp?error=corta");
            return;
        }

        if (!nuevaPassword.equals(confirmarPassword)) {
            response.sendRedirect(request.getContextPath() + "/vistas/settings.jsp?error=no_coinciden");
            return;
        }

        try (Connection conn = conexionBD.obtenerConexion()) {
            
            // 1. Verificar que la contraseña actual coincida
            String checkSql = "SELECT password_hash FROM usuario WHERE nombre = ?";
            try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
                checkStmt.setString(1, usuarioActual);
                try (ResultSet rs = checkStmt.executeQuery()) {
                    if (rs.next()) {
                        String hashGuardado = rs.getString("password_hash");
                        if (passwordActual == null || !Seguridad.cifrarPassword(passwordActual).equals(hashGuardado)) {
                            response.sendRedirect(request.getContextPath() + "/vistas/settings.jsp?error=password_incorrecta");
                            return;
                        }
                    }
                }
            }

            // 2. Actualizar la nueva contraseña en la base de datos
            String updateSql = "UPDATE usuario SET password_hash = ? WHERE nombre = ?";
            try (PreparedStatement updateStmt = conn.prepareStatement(updateSql)) {
                updateStmt.setString(1, Seguridad.cifrarPassword(nuevaPassword));
                updateStmt.setString(2, usuarioActual);
                updateStmt.executeUpdate();
            }

            response.sendRedirect(request.getContextPath() + "/vistas/settings.jsp?pass_actualizado=exito");

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/vistas/settings.jsp?error=bd");
        }
    }
}