package com.quanlythuetro.dao;

import com.quanlythuetro.model.RentalRoom;
import com.quanlythuetro.util.DBConnection;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class RentalRoomDAO {
    private static final String BASE_SELECT_SQL =
            "SELECT r.room_id, r.tenant_name, r.phone_number, r.start_date, " +
            "r.payment_method_id, pm.payment_method_name, r.note " +
            "FROM rental_rooms r " +
            "INNER JOIN payment_methods pm ON r.payment_method_id = pm.payment_method_id ";

    private static final String SEARCH_WHERE_SQL =
            "WHERE LOWER(CONCAT('PT-', LPAD(r.room_id, 3, '0'))) LIKE LOWER(?) " +
            "OR LOWER(r.tenant_name) LIKE LOWER(?) " +
            "OR r.phone_number LIKE ? ";

    private static final String ORDER_BY_SQL = "ORDER BY r.room_id ASC";

    private static final String INSERT_SQL =
            "INSERT INTO rental_rooms (tenant_name, phone_number, start_date, payment_method_id, note) " +
            "VALUES (?, ?, ?, ?, ?)";

    public List<RentalRoom> findAll(String keyword) throws SQLException {
        String trimmedKeyword = keyword == null ? "" : keyword.trim();
        boolean hasKeyword = !trimmedKeyword.isEmpty();
        String sql = hasKeyword
                ? BASE_SELECT_SQL + SEARCH_WHERE_SQL + ORDER_BY_SQL
                : BASE_SELECT_SQL + ORDER_BY_SQL;

        List<RentalRoom> rooms = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (hasKeyword) {
                String pattern = "%" + trimmedKeyword + "%";
                ps.setString(1, pattern);
                ps.setString(2, pattern);
                ps.setString(3, pattern);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    RentalRoom room = new RentalRoom();
                    room.setRoomId(rs.getInt("room_id"));
                    room.setTenantName(rs.getString("tenant_name"));
                    room.setPhoneNumber(rs.getString("phone_number"));
                    Date sqlDate = rs.getDate("start_date");
                    room.setStartDate(sqlDate != null ? sqlDate.toLocalDate() : null);
                    room.setPaymentMethodId(rs.getInt("payment_method_id"));
                    room.setPaymentMethodName(rs.getString("payment_method_name"));
                    room.setNote(rs.getString("note"));
                    rooms.add(room);
                }
            }
        }
        return rooms;
    }

    public int insert(RentalRoom room) throws SQLException {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(INSERT_SQL, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, room.getTenantName());
            ps.setString(2, room.getPhoneNumber());
            ps.setDate(3, Date.valueOf(room.getStartDate()));
            ps.setInt(4, room.getPaymentMethodId());
            if (room.getNote() == null || room.getNote().trim().isEmpty()) {
                ps.setNull(5, Types.VARCHAR);
            } else {
                ps.setString(5, room.getNote().trim());
            }
            ps.executeUpdate();

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int generatedId = keys.getInt(1);
                    room.setRoomId(generatedId);
                    return generatedId;
                }
            }
        }
        return -1;
    }

    public int deleteByIds(List<Integer> roomIds) throws SQLException {
        if (roomIds == null || roomIds.isEmpty()) {
            return 0;
        }
        String placeholders = String.join(",", Collections.nCopies(roomIds.size(), "?"));
        String sql = "DELETE FROM rental_rooms WHERE room_id IN (" + placeholders + ")";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < roomIds.size(); i++) {
                ps.setInt(i + 1, roomIds.get(i));
            }
            return ps.executeUpdate();
        }
    }
}
