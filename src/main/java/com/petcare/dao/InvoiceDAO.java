package com.petcare.dao;

import com.petcare.model.Invoice;
import com.petcare.model.InvoiceItem;
import com.petcare.model.Prescription;
import com.petcare.util.DBConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class InvoiceDAO {

    private static final String BASE_SELECT =
        "SELECT inv.*, u.full_name AS customer_name, p.name AS pet_name, "
      + "u_d.full_name AS doctor_name, a.appointment_date "
      + "FROM invoices inv "
      + "JOIN users u ON inv.customer_id = u.id "
      + "JOIN appointments a ON inv.appointment_id = a.id "
      + "JOIN pets p ON a.pet_id = p.id "
      + "JOIN users u_d ON a.doctor_id = u_d.id ";

    public Invoice findById(int id) throws SQLException {
        String sql = BASE_SELECT + "WHERE inv.id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Invoice inv = mapRow(rs);
                    inv.setItems(findItemsByInvoice(inv.getId()));
                    return inv;
                }
            }
        }
        return null;
    }

    public Invoice findByAppointmentId(int appointmentId) throws SQLException {
        String sql = BASE_SELECT + "WHERE inv.appointment_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, appointmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Invoice inv = mapRow(rs);
                    inv.setItems(findItemsByInvoice(inv.getId()));
                    return inv;
                }
            }
        }
        return null;
    }

    public List<Invoice> findByCustomer(int customerId) throws SQLException {
        String sql = BASE_SELECT + "WHERE inv.customer_id = ? ORDER BY inv.created_at DESC";
        List<Invoice> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        }
        return list;
    }

    public List<Invoice> findAll() throws SQLException {
        String sql = BASE_SELECT + "ORDER BY inv.created_at DESC";
        List<Invoice> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) list.add(mapRow(rs));
        }
        return list;
    }

    public List<Invoice> findPaginated(int offset, int limit) throws SQLException {
        String sql = BASE_SELECT + "ORDER BY inv.created_at DESC LIMIT ? OFFSET ?";
        List<Invoice> list = new ArrayList<>();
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

    public int countAll() throws SQLException {
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM invoices")) {
            if (rs.next()) return rs.getInt(1);
        }
        return 0;
    }

    /**
     * Auto-create invoice when appointment is COMPLETED.
     * Consultation fee + prescription medicines.
     */
    public Invoice createFromAppointment(int appointmentId, int customerId,
            BigDecimal consultationFee, String doctorName,
            List<Prescription> prescriptions) throws SQLException {

        Invoice invoice = new Invoice();
        invoice.setAppointmentId(appointmentId);
        invoice.setCustomerId(customerId);

        List<InvoiceItem> items = new ArrayList<>();
        BigDecimal subtotal = BigDecimal.ZERO;

        // Consultation fee item
        InvoiceItem consult = new InvoiceItem(
            InvoiceItem.ItemType.CONSULTATION,
            "Phí khám bệnh - " + doctorName, 1, consultationFee);
        items.add(consult);
        subtotal = subtotal.add(consultationFee);

        // Medicine items from prescriptions
        if (prescriptions != null) {
            for (Prescription p : prescriptions) {
                BigDecimal itemTotal = p.getTotal();
                InvoiceItem med = new InvoiceItem(
                    InvoiceItem.ItemType.MEDICINE,
                    p.getMedicineName() + " (" + p.getQuantity() + " " + p.getMedicineUnit() + ")",
                    p.getQuantity(), p.getMedicinePrice());
                items.add(med);
                subtotal = subtotal.add(itemTotal);
            }
        }

        invoice.setSubtotal(subtotal);
        invoice.setDiscount(BigDecimal.ZERO);
        invoice.setTax(BigDecimal.ZERO);
        invoice.setTotal(subtotal);
        invoice.setItems(items);

        // Save to DB
        String sql = "INSERT INTO invoices (appointment_id, customer_id, subtotal, discount, tax, total, status) VALUES (?,?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, appointmentId);
            ps.setInt(2, customerId);
            ps.setBigDecimal(3, invoice.getSubtotal());
            ps.setBigDecimal(4, invoice.getDiscount());
            ps.setBigDecimal(5, invoice.getTax());
            ps.setBigDecimal(6, invoice.getTotal());
            ps.setString(7, Invoice.Status.PENDING.name());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) invoice.setId(keys.getInt(1));
            }
        }

        // Save items
        String itemSql = "INSERT INTO invoice_items (invoice_id, item_type, description, quantity, unit_price, total) VALUES (?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(itemSql)) {
            for (InvoiceItem item : items) {
                ps.setInt(1, invoice.getId());
                ps.setString(2, item.getItemType().name());
                ps.setString(3, item.getDescription());
                ps.setInt(4, item.getQuantity());
                ps.setBigDecimal(5, item.getUnitPrice());
                ps.setBigDecimal(6, item.getTotal());
                ps.addBatch();
            }
            ps.executeBatch();
        }

        return invoice;
    }

    public boolean markAsPaid(int invoiceId, String paymentMethod, int pointsUsed, BigDecimal discount) throws SQLException {
        String sql = "UPDATE invoices SET status='PAID', payment_method=?, points_used=?, discount=?, total=subtotal-?, paid_at=NOW() WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, paymentMethod);
            ps.setInt(2, pointsUsed);
            ps.setBigDecimal(3, discount);
            ps.setBigDecimal(4, discount);
            ps.setInt(5, invoiceId);
            return ps.executeUpdate() > 0;
        }
    }

    public List<InvoiceItem> findItemsByInvoice(int invoiceId) throws SQLException {
        String sql = "SELECT * FROM invoice_items WHERE invoice_id = ?";
        List<InvoiceItem> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, invoiceId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    InvoiceItem item = new InvoiceItem();
                    item.setId(rs.getInt("id"));
                    item.setInvoiceId(rs.getInt("invoice_id"));
                    item.setItemType(InvoiceItem.ItemType.valueOf(rs.getString("item_type")));
                    item.setDescription(rs.getString("description"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setUnitPrice(rs.getBigDecimal("unit_price"));
                    item.setTotal(rs.getBigDecimal("total"));
                    list.add(item);
                }
            }
        }
        return list;
    }

    private Invoice mapRow(ResultSet rs) throws SQLException {
        Invoice inv = new Invoice();
        inv.setId(rs.getInt("id"));
        inv.setAppointmentId(rs.getInt("appointment_id"));
        inv.setCustomerId(rs.getInt("customer_id"));
        inv.setSubtotal(rs.getBigDecimal("subtotal"));
        inv.setDiscount(rs.getBigDecimal("discount"));
        inv.setTax(rs.getBigDecimal("tax"));
        inv.setTotal(rs.getBigDecimal("total"));
        inv.setPointsUsed(rs.getInt("points_used"));
        inv.setStatus(Invoice.Status.valueOf(rs.getString("status")));
        String pm = rs.getString("payment_method");
        if (pm != null) inv.setPaymentMethod(Invoice.PaymentMethod.valueOf(pm));
        Timestamp paidAt = rs.getTimestamp("paid_at");
        if (paidAt != null) inv.setPaidAt(paidAt.toLocalDateTime());
        inv.setNotes(rs.getString("notes"));
        Timestamp created = rs.getTimestamp("created_at");
        if (created != null) inv.setCreatedAt(created.toLocalDateTime());
        inv.setCustomerName(rs.getString("customer_name"));
        inv.setPetName(rs.getString("pet_name"));
        inv.setDoctorName(rs.getString("doctor_name"));
        Timestamp appDate = rs.getTimestamp("appointment_date");
        if (appDate != null) inv.setAppointmentDate(appDate.toLocalDateTime());
        return inv;
    }
}
