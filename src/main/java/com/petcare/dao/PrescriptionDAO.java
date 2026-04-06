package com.petcare.dao;

import com.petcare.model.Prescription;
import com.petcare.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PrescriptionDAO {

    public List<Prescription> findByMedicalRecord(int medicalRecordId) throws SQLException {
        String sql = "SELECT pr.*, m.name AS medicine_name, m.unit AS medicine_unit, m.price_per_unit AS medicine_price "
                   + "FROM prescriptions pr JOIN medicines m ON pr.medicine_id = m.id WHERE pr.medical_record_id = ?";
        List<Prescription> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, medicalRecordId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public int insert(Prescription p) throws SQLException {
        String sql = "INSERT INTO prescriptions (medical_record_id, medicine_id, quantity, dosage, notes) VALUES (?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, p.getMedicalRecordId());
            ps.setInt(2, p.getMedicineId());
            ps.setInt(3, p.getQuantity());
            ps.setString(4, p.getDosage());
            ps.setString(5, p.getNotes());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        }
        return -1;
    }

    public boolean deleteByMedicalRecord(int medicalRecordId) throws SQLException {
        String sql = "DELETE FROM prescriptions WHERE medical_record_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, medicalRecordId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM prescriptions WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private Prescription mapRow(ResultSet rs) throws SQLException {
        Prescription p = new Prescription();
        p.setId(rs.getInt("id"));
        p.setMedicalRecordId(rs.getInt("medical_record_id"));
        p.setMedicineId(rs.getInt("medicine_id"));
        p.setQuantity(rs.getInt("quantity"));
        p.setDosage(rs.getString("dosage"));
        p.setNotes(rs.getString("notes"));
        p.setMedicineName(rs.getString("medicine_name"));
        p.setMedicineUnit(rs.getString("medicine_unit"));
        p.setMedicinePrice(rs.getBigDecimal("medicine_price"));
        return p;
    }
}
