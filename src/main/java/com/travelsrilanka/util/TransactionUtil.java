package com.travelsrilanka.util;

import java.sql.Connection;
import java.sql.SQLException;

public class TransactionUtil {
    
    @FunctionalInterface
    public interface TransactionCallback<T> {
        T execute(Connection conn) throws SQLException;
    }
    
    public static <T> T executeInTransaction(TransactionCallback<T> callback) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseUtil.getConnection();
            conn.setAutoCommit(false);
            
            T result = callback.execute(conn);
            
            conn.commit();
            return result;
            
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException rollbackEx) {
                    e.addSuppressed(rollbackEx);
                }
            }
            throw e;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException e) {
                    // Log error but don't throw
                    e.printStackTrace();
                }
            }
        }
    }
    
    public static void executeInTransaction(TransactionCallbackVoid callback) throws SQLException {
        executeInTransaction(conn -> {
            callback.execute(conn);
            return null;
        });
    }
    
    @FunctionalInterface
    public interface TransactionCallbackVoid {
        void execute(Connection conn) throws SQLException;
    }
}
