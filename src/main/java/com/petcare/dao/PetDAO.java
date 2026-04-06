package com.petcare.dao;

import com.petcare.model.Pet;
import com.petcare.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PetDAO {

    private static final String BASE_SELECT =
        "SELECT p.*, u.full_name AS owner_name FROM pets p JOIN users u ON p.owner_id = u.id ";

    public Pet findById(int id) throws SQLException {
        String sql = BASE_SELECT + "WHERE p.id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public List<Pet> findByOwner(int ownerId) throws SQLException {
        String sql = BASE_SELECT + "WHERE p.owner_id = ? AND p.is_active = 1 ORDER BY p.name";
        List<Pet> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Pet> findAll() throws SQLException {
        String sql = BASE_SELECT + "WHERE p.is_active = 1 ORDER BY u.full_name, p.name";
        List<Pet> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public int countByOwner(int ownerId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM pets WHERE owner_id = ? AND is_active = 1";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    public int insert(Pet pet) throws SQLException {
        String sql = "INSERT INTO pets (owner_id, name, species, breed, age, weight, photo_url, notes) VALUES (?,?,?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, pet.getOwnerId());
            ps.setString(2, pet.getName());
            ps.setString(3, pet.getSpecies());
            ps.setString(4, pet.getBreed());
            ps.setInt(5, pet.getAge());
            ps.setBigDecimal(6, pet.getWeight());
            ps.setString(7, pet.getPhotoUrl());
            ps.setString(8, pet.getNotes());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        }
        return -1;
    }

    public boolean update(Pet pet) throws SQLException {
        String sql = "UPDATE pets SET name=?, species=?, breed=?, age=?, weight=?, photo_url=?, notes=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, pet.getName());
            ps.setString(2, pet.getSpecies());
            ps.setString(3, pet.getBreed());
            ps.setInt(4, pet.getAge());
            ps.setBigDecimal(5, pet.getWeight());
            ps.setString(6, pet.getPhotoUrl());
            ps.setString(7, pet.getNotes());
            ps.setInt(8, pet.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "UPDATE pets SET is_active = 0 WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private Pet mapRow(ResultSet rs) throws SQLException {
        Pet p = new Pet();
        p.setId(rs.getInt("id"));
        p.setOwnerId(rs.getInt("owner_id"));
        p.setName(rs.getString("name"));
        p.setSpecies(rs.getString("species"));
        p.setBreed(rs.getString("breed"));
        p.setAge(rs.getInt("age"));
        BigDecimal w = rs.getBigDecimal("weight");
        if (w != null) p.setWeight(w);
        p.setPhotoUrl(rs.getString("photo_url"));
        p.setNotes(rs.getString("notes"));
        p.setActive(rs.getBoolean("is_active"));
        Timestamp ts = rs.getTimestamp("created_at");
        if (ts != null) p.setCreatedAt(ts.toLocalDateTime());
        try { p.setOwnerName(rs.getString("owner_name")); } catch (SQLException ignored) {}
        return p;
    }
}
