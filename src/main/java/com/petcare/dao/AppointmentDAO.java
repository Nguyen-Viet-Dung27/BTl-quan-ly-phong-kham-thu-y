package com.petcare.dao;

import com.petcare.model.Appointment;
import com.petcare.util.DBConnection;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;

import java.util.List;

/**
 * AppointmentDAO - full CRUD + status management + priority sorting.
 * Priority: WAITING > IN_PROGRESS > COMPLETED > CANCELLED (using Appointment.STATUS_COMPARATOR)
 */
public class AppointmentDAO {

    private static final String BASE_SELECT =
        "SELECT a.*, p.name AS pet_name, p.species AS pet_species, "
      + "u_d.full_name AS doctor_name, u_c.full_name AS customer_name, u_c.phone AS customer_phone "
      + "FROM appointments a "
      + "JOIN pets p ON a.pet_id = p.id "
      + "JOIN users u_d ON a.doctor_id = u_d.id "
      + "JOIN users u_c ON a.customer_id = u_c.id ";

    public Appointment findById(int id) throws SQLException {
        String sql = BASE_SELECT + "WHERE a.id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        }
        return null;
    }

    public List<Appointment> findAll() throws SQLException {
        String sql = BASE_SELECT + "ORDER BY FIELD(a.status,'WAITING','IN_PROGRESS','COMPLETED','CANCELLED'), a.appointment_date";
        List<Appointment> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public List<Appointment> findByCustomer(int customerId) throws SQLException {
        String sql = BASE_SELECT + "WHERE a.customer_id = ? ORDER BY FIELD(a.status,'WAITING','IN_PROGRESS','COMPLETED','CANCELLED'), a.appointment_date";
        List<Appointment> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Appointment> findByDoctor(int doctorId) throws SQLException {
        String sql = BASE_SELECT + "WHERE a.doctor_id = ? ORDER BY FIELD(a.status,'WAITING','IN_PROGRESS','COMPLETED','CANCELLED'), a.appointment_date";
        List<Appointment> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Appointment> findPaginated(int offset, int limit) throws SQLException {
        String sql = BASE_SELECT + "ORDER BY FIELD(a.status,'WAITING','IN_PROGRESS','COMPLETED','CANCELLED'), a.appointment_date LIMIT ? OFFSET ?";
        List<Appointment> list = new ArrayList<>();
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

    public List<Appointment> findByDoctorPaginated(int doctorId, int offset, int limit) throws SQLException {
        String sql = BASE_SELECT + "WHERE a.doctor_id = ? ORDER BY FIELD(a.status,'WAITING','IN_PROGRESS','COMPLETED','CANCELLED'), a.appointment_date LIMIT ? OFFSET ?";
        List<Appointment> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setInt(2, limit);
            ps.setInt(3, offset);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public int countAll() throws SQLException {
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM appointments")) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    public int countByDoctor(int doctorId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM appointments WHERE doctor_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        }
        return 0;
    }

    // Appointments within next 24 hours (for reminders)
    public List<Appointment> findUpcomingWithin24Hours(int userId, boolean isDoctor) throws SQLException {
        String field = isDoctor ? "a.doctor_id" : "a.customer_id";
        String sql = BASE_SELECT
            + "WHERE " + field + " = ? AND a.status = 'WAITING' "
            + "AND a.appointment_date BETWEEN NOW() AND DATE_ADD(NOW(), INTERVAL 24 HOUR)";
        List<Appointment> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public int insert(Appointment a) throws SQLException {
        String sql = "INSERT INTO appointments (pet_id, doctor_id, customer_id, appointment_date, time_slot, status, reason, notes) VALUES (?,?,?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, a.getPetId());
            ps.setInt(2, a.getDoctorId());
            ps.setInt(3, a.getCustomerId());
            ps.setTimestamp(4, Timestamp.valueOf(a.getAppointmentDate()));
            ps.setString(5, a.getTimeSlot());
            ps.setString(6, a.getStatus().name());
            ps.setString(7, a.getReason());
            ps.setString(8, a.getNotes());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        }
        return -1;
    }

    public boolean updateStatus(int id, Appointment.Status status) throws SQLException {
        String sql = "UPDATE appointments SET status=?, updated_at=NOW() WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status.name());
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean update(Appointment a) throws SQLException {
        String sql = "UPDATE appointments SET pet_id=?, doctor_id=?, appointment_date=?, time_slot=?, status=?, reason=?, notes=?, updated_at=NOW() WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, a.getPetId());
            ps.setInt(2, a.getDoctorId());
            ps.setTimestamp(3, Timestamp.valueOf(a.getAppointmentDate()));
            ps.setString(4, a.getTimeSlot());
            ps.setString(5, a.getStatus().name());
            ps.setString(6, a.getReason());
            ps.setString(7, a.getNotes());
            ps.setInt(8, a.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM appointments WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    // Check for time conflict on the same doctor
    public boolean hasTimeConflict(int doctorId, LocalDateTime dateTime, int excludeId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM appointments WHERE doctor_id=? AND status != 'CANCELLED' "
                   + "AND appointment_date BETWEEN ? AND ? AND id != ?";
        LocalDateTime start = dateTime.minusMinutes(30);
        LocalDateTime end   = dateTime.plusMinutes(30);
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setTimestamp(2, Timestamp.valueOf(start));
            ps.setTimestamp(3, Timestamp.valueOf(end));
            ps.setInt(4, excludeId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        }
        return false;
    }

    private Appointment mapRow(ResultSet rs) throws SQLException {
        Appointment a = new Appointment();
        a.setId(rs.getInt("id"));
        a.setPetId(rs.getInt("pet_id"));
        a.setDoctorId(rs.getInt("doctor_id"));
        a.setCustomerId(rs.getInt("customer_id"));
        Timestamp ts = rs.getTimestamp("appointment_date");
        if (ts != null) a.setAppointmentDate(ts.toLocalDateTime());
        a.setTimeSlot(rs.getString("time_slot"));
        a.setStatus(Appointment.Status.valueOf(rs.getString("status")));
        a.setReason(rs.getString("reason"));
        a.setNotes(rs.getString("notes"));
        Timestamp created = rs.getTimestamp("created_at");
        if (created != null) a.setCreatedAt(created.toLocalDateTime());
        // Joined
        a.setPetName(rs.getString("pet_name"));
        a.setPetSpecies(rs.getString("pet_species"));
        a.setDoctorName(rs.getString("doctor_name"));
        a.setCustomerName(rs.getString("customer_name"));
        a.setCustomerPhone(rs.getString("customer_phone"));
        return a;
    }
}
