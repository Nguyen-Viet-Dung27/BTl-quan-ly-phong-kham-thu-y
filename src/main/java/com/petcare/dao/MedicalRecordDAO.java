package com.petcare.dao;

import com.petcare.model.MedicalRecord;
import com.petcare.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MedicalRecordDAO {

    private static final String BASE_SELECT =
        "SELECT mr.*, p.name AS pet_name, p.species AS pet_species, "
      + "u_d.full_name AS doctor_name, u_c.full_name AS customer_name, a.appointment_date "
      + "FROM medical_records mr "
      + "JOIN appointments a ON mr.appointment_id = a.id "
      + "JOIN pets p ON a.pet_id = p.id "
      + "JOIN users u_d ON a.doctor_id = u_d.id "
      + "JOIN users u_c ON a.customer_id = u_c.id ";

    public MedicalRecord findById(int id) throws SQLException {
        String sql = BASE_SELECT + "WHERE mr.id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public MedicalRecord findByAppointmentId(int appointmentId) throws SQLException {
        String sql = BASE_SELECT + "WHERE mr.appointment_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, appointmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public List<MedicalRecord> findByDoctor(int doctorId) throws SQLException {
        String sql = BASE_SELECT + "WHERE a.doctor_id = ? ORDER BY mr.created_at DESC";
        List<MedicalRecord> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<MedicalRecord> findByCustomer(int customerId) throws SQLException {
        String sql = BASE_SELECT + "WHERE a.customer_id = ? ORDER BY mr.created_at DESC";
        List<MedicalRecord> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<MedicalRecord> findByPet(int petId) throws SQLException {
        String sql = BASE_SELECT + "WHERE a.pet_id = ? ORDER BY mr.created_at DESC";
        List<MedicalRecord> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, petId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<MedicalRecord> findAll() throws SQLException {
        String sql = BASE_SELECT + "ORDER BY mr.created_at DESC";
        List<MedicalRecord> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public int insert(MedicalRecord mr) throws SQLException {
        String sql = "INSERT INTO medical_records (appointment_id, diagnosis, symptoms, treatment, follow_up_date, weight, temperature, notes) VALUES (?,?,?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, mr.getAppointmentId());
            ps.setString(2, mr.getDiagnosis());
            ps.setString(3, mr.getSymptoms());
            ps.setString(4, mr.getTreatment());
            ps.setDate(5, mr.getFollowUpDate() != null ? Date.valueOf(mr.getFollowUpDate()) : null);
            ps.setBigDecimal(6, mr.getWeight());
            ps.setBigDecimal(7, mr.getTemperature());
            ps.setString(8, mr.getNotes());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        }
        return -1;
    }

    public boolean update(MedicalRecord mr) throws SQLException {
        String sql = "UPDATE medical_records SET diagnosis=?, symptoms=?, treatment=?, follow_up_date=?, weight=?, temperature=?, notes=?, updated_at=NOW() WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, mr.getDiagnosis());
            ps.setString(2, mr.getSymptoms());
            ps.setString(3, mr.getTreatment());
            ps.setDate(4, mr.getFollowUpDate() != null ? Date.valueOf(mr.getFollowUpDate()) : null);
            ps.setBigDecimal(5, mr.getWeight());
            ps.setBigDecimal(6, mr.getTemperature());
            ps.setString(7, mr.getNotes());
            ps.setInt(8, mr.getId());
            return ps.executeUpdate() > 0;
        }
    }

    private MedicalRecord mapRow(ResultSet rs) throws SQLException {
        MedicalRecord mr = new MedicalRecord();
        mr.setId(rs.getInt("id"));
        mr.setAppointmentId(rs.getInt("appointment_id"));
        mr.setDiagnosis(rs.getString("diagnosis"));
        mr.setSymptoms(rs.getString("symptoms"));
        mr.setTreatment(rs.getString("treatment"));
        Date fud = rs.getDate("follow_up_date");
        if (fud != null) mr.setFollowUpDate(fud.toLocalDate());
        BigDecimal w = rs.getBigDecimal("weight");
        if (w != null) mr.setWeight(w);
        BigDecimal t = rs.getBigDecimal("temperature");
        if (t != null) mr.setTemperature(t);
        mr.setNotes(rs.getString("notes"));
        Timestamp created = rs.getTimestamp("created_at");
        if (created != null) mr.setCreatedAt(created.toLocalDateTime());
        Timestamp updated = rs.getTimestamp("updated_at");
        if (updated != null) mr.setUpdatedAt(updated.toLocalDateTime());
        mr.setPetName(rs.getString("pet_name"));
        mr.setPetSpecies(rs.getString("pet_species"));
        mr.setDoctorName(rs.getString("doctor_name"));
        mr.setCustomerName(rs.getString("customer_name"));
        Timestamp appDate = rs.getTimestamp("appointment_date");
        if (appDate != null) mr.setAppointmentDate(appDate.toLocalDateTime());
        return mr;
    }
}
