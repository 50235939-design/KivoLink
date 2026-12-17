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

@WebServlet("/login")
public class logInSv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Eliminar espacios en blanco accidentales al inicio y final
        if (email != null) email = email.trim();
        if (password != null) password = password.trim();

        // Consulta en la base de datos 'kivolink', tabla 'usuario'
        String sql = "SELECT * FROM usuario WHERE mail = ? AND password_hash = ?";

        try (Connection conn = conexionBD.obtenerConexion();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, email);
            stmt.setString(2, Seguridad.cifrarPassword(password));

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    // Guardar los datos del usuario en la sesión HTTP
                    HttpSession session = request.getSession();
                    session.setAttribute("usuarioLogueado", rs.getString("nombre"));
                    session.setAttribute("emailLogueado", rs.getString("mail"));
                    session.setAttribute("tipoUsuario", rs.getString("tipo_usuario"));

                    // Redirección exitosa al index.jsp
                    response.sendRedirect(request.getContextPath() + "/index.jsp");
                } else {
                    request.setAttribute("error", "credenciales");
                    request.getRequestDispatcher("/vistas/login.jsp").forward(request, response);
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "bd");
            request.getRequestDispatcher("/vistas/login.jsp").forward(request, response);
        }
    }
}