package com.petcare.dao;

import com.petcare.model.DoctorProfile;
import com.petcare.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * DoctorDAO - handles doctor_profiles table operations with JOIN to users.
 */
public class DoctorDAO {

    public DoctorProfile findByUserId(int userId) throws SQLException {
        String sql = "SELECT dp.*, u.full_name, u.email, u.phone, u.avatar_url, u.is_active "
                   + "FROM doctor_profiles dp JOIN users u ON dp.user_id = u.id WHERE dp.user_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public DoctorProfile findById(int id) throws SQLException {
        String sql = "SELECT dp.*, u.full_name, u.email, u.phone, u.avatar_url, u.is_active "
                   + "FROM doctor_profiles dp JOIN users u ON dp.user_id = u.id WHERE dp.id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public List<DoctorProfile> findAll() throws SQLException {
        String sql = "SELECT dp.*, u.full_name, u.email, u.phone, u.avatar_url, u.is_active "
                   + "FROM doctor_profiles dp JOIN users u ON dp.user_id = u.id ORDER BY u.full_name";
        List<DoctorProfile> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public List<DoctorProfile> findAllActive() throws SQLException {
        String sql = "SELECT dp.*, u.full_name, u.email, u.phone, u.avatar_url, u.is_active "
                   + "FROM doctor_profiles dp JOIN users u ON dp.user_id = u.id "
                   + "WHERE u.is_active = 1 ORDER BY u.full_name";
        List<DoctorProfile> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public List<DoctorProfile> findPaginated(int offset, int limit) throws SQLException {
        String sql = "SELECT dp.*, u.full_name, u.email, u.phone, u.avatar_url, u.is_active "
                   + "FROM doctor_profiles dp JOIN users u ON dp.user_id = u.id "
                   + "ORDER BY u.full_name LIMIT ? OFFSET ?";
        List<DoctorProfile> list = new ArrayList<>();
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
        String sql = "SELECT COUNT(*) FROM doctor_profiles dp JOIN users u ON dp.user_id = u.id";
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    public int insert(DoctorProfile dp) throws SQLException {
        String sql = "INSERT INTO doctor_profiles (user_id, specialization, bio, experience_years, consultation_fee) VALUES (?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, dp.getUserId());
            ps.setString(2, dp.getSpecialization());
            ps.setString(3, dp.getBio());
            ps.setInt(4, dp.getExperienceYears());
            ps.setBigDecimal(5, dp.getConsultationFee());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        }
        return -1;
    }

    public boolean update(DoctorProfile dp) throws SQLException {
        String sql = "UPDATE doctor_profiles SET specialization=?, bio=?, experience_years=?, consultation_fee=? WHERE user_id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, dp.getSpecialization());
            ps.setString(2, dp.getBio());
            ps.setInt(3, dp.getExperienceYears());
            ps.setBigDecimal(4, dp.getConsultationFee());
            ps.setInt(5, dp.getUserId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int userId) throws SQLException {
        String sql = "DELETE FROM doctor_profiles WHERE user_id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            return ps.executeUpdate() > 0;
        }
    }

    private DoctorProfile mapRow(ResultSet rs) throws SQLException {
        DoctorProfile dp = new DoctorProfile();
        dp.setId(rs.getInt("id"));
        dp.setUserId(rs.getInt("user_id"));
        dp.setSpecialization(rs.getString("specialization"));
        dp.setBio(rs.getString("bio"));
        dp.setExperienceYears(rs.getInt("experience_years"));
        BigDecimal fee = rs.getBigDecimal("consultation_fee");
        dp.setConsultationFee(fee != null ? fee : BigDecimal.ZERO);
        BigDecimal rating = rs.getBigDecimal("rating");
        dp.setRating(rating != null ? rating : BigDecimal.valueOf(5.0));
        dp.setFullName(rs.getString("full_name"));
        dp.setEmail(rs.getString("email"));
        dp.setPhone(rs.getString("phone"));
        dp.setAvatarUrl(rs.getString("avatar_url"));
        dp.setActive(rs.getBoolean("is_active"));
        return dp;
    }
}
