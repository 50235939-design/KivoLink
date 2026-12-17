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

@WebServlet("/registro")
public class registroSv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");

        String usuario = request.getParameter("usuario");
        String genero = request.getParameter("genero");
        String fechaNac = request.getParameter("FechaNacimiento");
        String provincia = request.getParameter("provincia");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String tipoUsuario = "cliente";

        if (usuario != null) usuario = usuario.trim();
        if (email != null) email = email.trim();

        try (Connection conn = conexionBD.obtenerConexion()) {
            
            // 1. Verificar si el usuario o el correo ya existen
            String checkSql = "SELECT nombre, mail FROM usuario WHERE nombre = ? OR mail = ?";
            try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
                checkStmt.setString(1, usuario);
                checkStmt.setString(2, email);
                
                try (ResultSet rs = checkStmt.executeQuery()) {
                    if (rs.next()) {
                        String nombreExistente = rs.getString("nombre");
                        String mailExistente = rs.getString("mail");

                        if (usuario.equalsIgnoreCase(nombreExistente)) {
                            request.setAttribute("error", "usuario_duplicado");
                            request.getRequestDispatcher("/vistas/register.jsp").forward(request, response);
                            return;
                        }
                        if (email.equalsIgnoreCase(mailExistente)) {
                            request.setAttribute("error", "mail_duplicado");
                            request.getRequestDispatcher("/vistas/register.jsp").forward(request, response);
                            return;
                        }
                    }
                }
            }

            // 2. Insertar nuevo usuario si no hay duplicados
            String sql = "INSERT INTO usuario (nombre, genero, fecha_nac, direccion, mail, password_hash, tipo_usuario) VALUES (?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, usuario);
                stmt.setString(2, genero);
                stmt.setString(3, fechaNac);
                stmt.setString(4, provincia);
                stmt.setString(5, email);
                stmt.setString(6, Seguridad.cifrarPassword(password));
                stmt.setString(7, tipoUsuario);

                stmt.executeUpdate();
            }

            // Al ser exitoso, redirige al nuevo login.jsp
            response.sendRedirect(request.getContextPath() + "/vistas/login.jsp?registro=exito");

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "bd");
            request.getRequestDispatcher("/vistas/register.jsp").forward(request, response);
        }
    }
}