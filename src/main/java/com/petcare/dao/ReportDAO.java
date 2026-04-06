package com.petcare.dao;

import com.petcare.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.LinkedHashMap;
import java.util.Map;

/**
 * ReportDAO - aggregation queries for admin reports.
 * Uses COUNT, SUM, GROUP BY - no SQL in JSP/Controller.
 */
public class ReportDAO {

    // ── Count stats ───────────────────────────────────────────────────────────
    public int countTotalAppointments() throws SQLException {
        return countSingle("SELECT COUNT(*) FROM appointments");
    }

    public int countAppointmentsToday() throws SQLException {
        return countSingle("SELECT COUNT(*) FROM appointments WHERE DATE(appointment_date) = CURDATE()");
    }

    public int countAppointmentsThisMonth() throws SQLException {
        return countSingle("SELECT COUNT(*) FROM appointments WHERE YEAR(appointment_date)=YEAR(NOW()) AND MONTH(appointment_date)=MONTH(NOW())");
    }

    public int countTotalCustomers() throws SQLException {
        return countSingle("SELECT COUNT(*) FROM users WHERE role = 'CUSTOMER' AND is_active = 1");
    }

    public int countTotalDoctors() throws SQLException {
        return countSingle("SELECT COUNT(*) FROM users WHERE role = 'DOCTOR' AND is_active = 1");
    }

    public int countTotalPets() throws SQLException {
        return countSingle("SELECT COUNT(*) FROM pets WHERE is_active = 1");
    }

    public int countPendingInvoices() throws SQLException {
        return countSingle("SELECT COUNT(*) FROM invoices WHERE status = 'PENDING'");
    }

    // ── Revenue stats ─────────────────────────────────────────────────────────
    public BigDecimal totalRevenue() throws SQLException {
        return sumSingle("SELECT COALESCE(SUM(total), 0) FROM invoices WHERE status = 'PAID'");
    }

    public BigDecimal revenueThisMonth() throws SQLException {
        return sumSingle("SELECT COALESCE(SUM(total), 0) FROM invoices WHERE status='PAID' AND YEAR(paid_at)=YEAR(NOW()) AND MONTH(paid_at)=MONTH(NOW())");
    }

    public BigDecimal revenueToday() throws SQLException {
        return sumSingle("SELECT COALESCE(SUM(total), 0) FROM invoices WHERE status='PAID' AND DATE(paid_at) = CURDATE()");
    }

    // ── Return rate ───────────────────────────────────────────────────────────
    public double returnRate() throws SQLException {
        int totalCustomers = countSingle("SELECT COUNT(DISTINCT customer_id) FROM appointments");
        int returnCustomers = countSingle("SELECT COUNT(*) FROM (SELECT customer_id FROM appointments GROUP BY customer_id HAVING COUNT(*) > 1) x");
        if (totalCustomers == 0) return 0.0;
        return (double) returnCustomers / totalCustomers * 100.0;
    }

    // ── Daily appointments (last 7 days) ─────────────────────────────────────
    public Map<String, Integer> dailyAppointmentsLast7Days() throws SQLException {
        String sql = "SELECT DATE(appointment_date) AS d, COUNT(*) AS cnt "
                   + "FROM appointments WHERE appointment_date >= DATE_SUB(CURDATE(), INTERVAL 6 DAY) "
                   + "GROUP BY DATE(appointment_date) ORDER BY d";
        Map<String, Integer> map = new LinkedHashMap<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) map.put(rs.getString("d"), rs.getInt("cnt"));
        }
        return map;
    }

    // ── Monthly revenue (last 6 months) ──────────────────────────────────────
    public Map<String, BigDecimal> monthlyRevenueLast6Months() throws SQLException {
        String sql = "SELECT DATE_FORMAT(paid_at, '%Y-%m') AS m, COALESCE(SUM(total),0) AS rev "
                   + "FROM invoices WHERE status='PAID' AND paid_at >= DATE_SUB(NOW(), INTERVAL 6 MONTH) "
                   + "GROUP BY m ORDER BY m";
        Map<String, BigDecimal> map = new LinkedHashMap<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) map.put(rs.getString("m"), rs.getBigDecimal("rev"));
        }
        return map;
    }

    // ── Appointments by status ────────────────────────────────────────────────
    public Map<String, Integer> appointmentsByStatus() throws SQLException {
        String sql = "SELECT status, COUNT(*) AS cnt FROM appointments GROUP BY status";
        Map<String, Integer> map = new LinkedHashMap<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) map.put(rs.getString("status"), rs.getInt("cnt"));
        }
        return map;
    }

    // ── Top doctors by appointment count ─────────────────────────────────────
    public Map<String, Integer> topDoctorsByAppointments(int limit) throws SQLException {
        String sql = "SELECT u.full_name, COUNT(a.id) AS cnt FROM appointments a "
                   + "JOIN users u ON a.doctor_id = u.id GROUP BY a.doctor_id ORDER BY cnt DESC LIMIT " + limit;
        Map<String, Integer> map = new LinkedHashMap<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) map.put(rs.getString("full_name"), rs.getInt("cnt"));
        }
        return map;
    }

    // ── Helpers ───────────────────────────────────────────────────────────────
    private int countSingle(String sql) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    private BigDecimal sumSingle(String sql) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            if (rs.next()) return rs.getBigDecimal(1);
        }
        return BigDecimal.ZERO;
    }
}
