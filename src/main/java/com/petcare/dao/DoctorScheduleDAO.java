package com.petcare.dao;

import com.petcare.model.DoctorSchedule;
import com.petcare.util.DBConnection;

import java.sql.*;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

public class DoctorScheduleDAO {

    public List<DoctorSchedule> findByDoctor(int doctorId) throws SQLException {
        String sql = "SELECT ds.*, u.full_name AS doctor_name FROM doctor_schedules ds "
                   + "JOIN users u ON ds.doctor_id = u.id WHERE ds.doctor_id = ? ORDER BY FIELD(ds.day_of_week,'MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY','SATURDAY','SUNDAY'), ds.start_time";
        List<DoctorSchedule> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public boolean isDoctorAvailable(int doctorId, java.time.DayOfWeek day, LocalTime time) throws SQLException {
        String dayStr = day.name(); // Already upper
        String sql = "SELECT COUNT(*) FROM doctor_schedules WHERE doctor_id=? AND day_of_week=? AND start_time<=? AND end_time>=? AND is_available=1";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setString(2, dayStr);
            ps.setTime(3, Time.valueOf(time));
            ps.setTime(4, Time.valueOf(time));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1) > 0;
            }
        }
        return false;
    }

    public int insert(DoctorSchedule ds) throws SQLException {
        String sql = "INSERT INTO doctor_schedules (doctor_id, day_of_week, start_time, end_time, is_available) VALUES (?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, ds.getDoctorId());
            ps.setString(2, ds.getDayOfWeek().name());
            ps.setTime(3, Time.valueOf(ds.getStartTime()));
            ps.setTime(4, Time.valueOf(ds.getEndTime()));
            ps.setBoolean(5, ds.isAvailable());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        }
        return -1;
    }

    public boolean updateAvailability(int id, boolean available) throws SQLException {
        String sql = "UPDATE doctor_schedules SET is_available=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setBoolean(1, available);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM doctor_schedules WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }

    private DoctorSchedule mapRow(ResultSet rs) throws SQLException {
        DoctorSchedule ds = new DoctorSchedule();
        ds.setId(rs.getInt("id"));
        ds.setDoctorId(rs.getInt("doctor_id"));
        ds.setDayOfWeek(DoctorSchedule.DayOfWeek.valueOf(rs.getString("day_of_week")));
        Time st = rs.getTime("start_time");
        if (st != null) ds.setStartTime(st.toLocalTime());
        Time et = rs.getTime("end_time");
        if (et != null) ds.setEndTime(et.toLocalTime());
        ds.setAvailable(rs.getBoolean("is_available"));
        try { ds.setDoctorName(rs.getString("doctor_name")); } catch (SQLException ignored) {}
        return ds;
    }
}
