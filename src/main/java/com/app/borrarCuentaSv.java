package com.app;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/borrarCuenta")
public class borrarCuentaSv extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        
        if (session != null && session.getAttribute("usuarioLogueado") != null) {
            String nombreUsuario = (String) session.getAttribute("usuarioLogueado");
            
            // Borra el registro en la base de datos 'kivolink'
            String sql = "DELETE FROM usuario WHERE nombre = ?";
            
            try (Connection conn = conexionBD.obtenerConexion();
                 PreparedStatement stmt = conn.prepareStatement(sql)) {
                
                stmt.setString(1, nombreUsuario);
                stmt.executeUpdate();
                
                // Destruye la sesión del usuario
                session.invalidate();
                
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
        
        // Redirige al inicio cargando el estado sin sesión activa
        response.sendRedirect(request.getContextPath() + "/index.jsp");
    }
}