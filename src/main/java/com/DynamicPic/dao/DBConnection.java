package com.DynamicPic.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class DBConnection {

    private static final String URL =
            "jdbc:mysql://localhost:3306/dynamicpic_db"
            + "?useSSL=false&allowPublicKeyRetrieval=true"
            + "&serverTimezone=UTC&autoReconnect=true"
            + "&cachePrepStmts=true&useServerPrepStmts=true";
    private static final String USER     = "root";
    private static final String PASSWORD = "";

    private static final int POOL_SIZE  = 10;
    private static final int TIMEOUT_MS = 5000;

    private static final List<Connection> pool     = new ArrayList<>();
    private static final List<Connection> usedList = new ArrayList<>();
    private static boolean initialized = false;

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            for (int i = 0; i < POOL_SIZE; i++) {
                pool.add(createFresh());
            }
            initialized = true;
            System.out.println("[DBPool] Initialized " + POOL_SIZE + " connections.");
        } catch (Exception e) {
            System.err.println("[DBPool] INIT FAILED: " + e.getMessage());
        }
    }

    private static Connection createFresh() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    public static synchronized Connection getConnection() {
        if (!initialized) {
            try { return DriverManager.getConnection(URL, USER, PASSWORD); }
            catch (SQLException e) { throw new RuntimeException("DB unavailable.", e); }
        }

        long deadline = System.currentTimeMillis() + TIMEOUT_MS;
        while (pool.isEmpty()) {
            long remaining = deadline - System.currentTimeMillis();
            if (remaining <= 0)
                throw new RuntimeException("Connection pool exhausted after " + TIMEOUT_MS + "ms.");
            try { DBConnection.class.wait(remaining); }
            catch (InterruptedException ignored) { Thread.currentThread().interrupt(); }
        }

        Connection conn = pool.remove(pool.size() - 1);
        try {
            if (conn == null || conn.isClosed() || !conn.isValid(2))
                conn = createFresh();
        } catch (SQLException e) {
            try { conn = createFresh(); }
            catch (SQLException ex) { throw new RuntimeException("Cannot replace connection.", ex); }
        }

        usedList.add(conn);
        return wrapConnection(conn);
    }

    static synchronized void returnConnection(Connection conn) {
        usedList.remove(conn);
        pool.add(conn);
        DBConnection.class.notifyAll();
    }

    private static Connection wrapConnection(final Connection real) {
        return (Connection) java.lang.reflect.Proxy.newProxyInstance(
            Connection.class.getClassLoader(),
            new Class[]{ Connection.class },
            (proxy, method, args) -> {
                if ("close".equals(method.getName()))   { returnConnection(real); return null; }
                if ("isClosed".equals(method.getName())) { return real.isClosed(); }
                try { return method.invoke(real, args); }
                catch (java.lang.reflect.InvocationTargetException e) { throw e.getCause(); }
            }
        );
    }
}
