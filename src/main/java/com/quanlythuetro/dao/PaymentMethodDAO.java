package com.quanlythuetro.dao;

import com.quanlythuetro.model.PaymentMethod;
import com.quanlythuetro.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class PaymentMethodDAO {
    private static final String SELECT_ALL_SQL =
            "SELECT payment_method_id, payment_method_name FROM payment_methods ORDER BY payment_method_id ASC";
    private static final String EXISTS_BY_ID_SQL =
            "SELECT 1 FROM payment_methods WHERE payment_method_id = ?";

    public List<PaymentMethod> findAll() throws SQLException {
        List<PaymentMethod> methods = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(SELECT_ALL_SQL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                methods.add(new PaymentMethod(
                        rs.getInt("payment_method_id"),
                        rs.getString("payment_method_name")
                ));
            }
        }
        return methods;
    }

    public boolean existsById(int paymentMethodId) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(EXISTS_BY_ID_SQL)) {
            ps.setInt(1, paymentMethodId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }
}
