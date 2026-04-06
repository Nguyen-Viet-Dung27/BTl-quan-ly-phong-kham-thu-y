package com.petcare.dao;

import com.petcare.model.Medicine;
import com.petcare.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MedicineDAO {

    public Medicine findById(int id) throws SQLException {
        String sql = "SELECT * FROM medicines WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public List<Medicine> findAll() throws SQLException {
        String sql = "SELECT * FROM medicines WHERE is_active = 1 ORDER BY category, name";
        List<Medicine> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public List<Medicine> findAllIncludeInactive() throws SQLException {
        String sql = "SELECT * FROM medicines ORDER BY category, name";
        List<Medicine> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public List<Medicine> findPaginated(int offset, int limit) throws SQLException {
        String sql = "SELECT * FROM medicines WHERE is_active = 1 ORDER BY name LIMIT ? OFFSET ?";
        List<Medicine> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, limit);
            ps.setInt(2, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public int count() throws SQLException {
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM medicines WHERE is_active = 1")) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    public int insert(Medicine m) throws SQLException {
        String sql = "INSERT INTO medicines (name, unit, price_per_unit, stock_quantity, description, category) VALUES (?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, m.getName());
            ps.setString(2, m.getUnit());
            ps.setBigDecimal(3, m.getPricePerUnit());
            ps.setInt(4, m.getStockQuantity());
            ps.setString(5, m.getDescription());
            ps.setString(6, m.getCategory());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        }
        return -1;
    }

    public boolean update(Medicine m) throws SQLException {
        String sql = "UPDATE medicines SET name=?, unit=?, price_per_unit=?, stock_quantity=?, description=?, category=?, is_active=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, m.getName());
            ps.setString(2, m.getUnit());
            ps.setBigDecimal(3, m.getPricePerUnit());
            ps.setInt(4, m.getStockQuantity());
            ps.setString(5, m.getDescription());
            ps.setString(6, m.getCategory());
            ps.setBoolean(7, m.isActive());
            ps.setInt(8, m.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateStock(int id, int delta) throws SQLException {
        String sql = "UPDATE medicines SET stock_quantity = stock_quantity + ? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, delta);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "UPDATE medicines SET is_active = 0 WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private Medicine mapRow(ResultSet rs) throws SQLException {
        Medicine m = new Medicine();
        m.setId(rs.getInt("id"));
        m.setName(rs.getString("name"));
        m.setUnit(rs.getString("unit"));
        m.setPricePerUnit(rs.getBigDecimal("price_per_unit"));
        m.setStockQuantity(rs.getInt("stock_quantity"));
        m.setDescription(rs.getString("description"));
        m.setCategory(rs.getString("category"));
        m.setActive(rs.getBoolean("is_active"));
        Timestamp ts = rs.getTimestamp("created_at");
        if (ts != null) m.setCreatedAt(ts.toLocalDateTime());
        return m;
    }
}
