package com.app;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class conexionBD {

    private static final String URL     = "jdbc:mysql://p1cfvv.h.filess.io:3307/kivolink_nationalon?useSSL=false&allowPublicKeyRetrieval=true";
    private static final String USUARIO = "kivolink_nationalon";
    private static final String CLAVE   = "eb297d0c18e14aeb024f1a5e5e0a2f54b8694278";

    public static Connection obtenerConexion() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            return DriverManager.getConnection(URL, USUARIO, CLAVE);
        } catch (ClassNotFoundException e) {
            throw new SQLException("Driver JDBC de MySQL no encontrado", e);
        }
    }
}