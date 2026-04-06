package com.petcare.model;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/**
 * Invoice - billing document generated when appointment is COMPLETED.
 */
public class Invoice {

    public enum Status { PENDING, PAID, CANCELLED }
    public enum PaymentMethod { CASH, BANK_TRANSFER, LOYALTY_POINTS, MIXED }

    private int id;
    private int appointmentId;
    private int customerId;
    private BigDecimal subtotal;
    private BigDecimal discount;
    private BigDecimal tax;
    private BigDecimal total;
    private int pointsUsed;
    private Status status;
    private PaymentMethod paymentMethod;
    private LocalDateTime paidAt;
    private String notes;
    private LocalDateTime createdAt;

    // Joined
    private String customerName;
    private String petName;
    private String doctorName;
    private LocalDateTime appointmentDate;
    private List<InvoiceItem> items;

    public Invoice() {
        this.subtotal = BigDecimal.ZERO;
        this.discount = BigDecimal.ZERO;
        this.tax = BigDecimal.ZERO;
        this.total = BigDecimal.ZERO;
        this.status = Status.PENDING;
        this.paymentMethod = PaymentMethod.CASH;
        this.pointsUsed = 0;
    }

    // Getters and setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getAppointmentId() { return appointmentId; }
    public void setAppointmentId(int appointmentId) { this.appointmentId = appointmentId; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public BigDecimal getSubtotal() { return subtotal; }
    public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }

    public BigDecimal getDiscount() { return discount; }
    public void setDiscount(BigDecimal discount) { this.discount = discount; }

    public BigDecimal getTax() { return tax; }
    public void setTax(BigDecimal tax) { this.tax = tax; }

    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }

    public int getPointsUsed() { return pointsUsed; }
    public void setPointsUsed(int pointsUsed) { this.pointsUsed = pointsUsed; }

    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }

    public PaymentMethod getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(PaymentMethod paymentMethod) { this.paymentMethod = paymentMethod; }

    public LocalDateTime getPaidAt() { return paidAt; }
    public void setPaidAt(LocalDateTime paidAt) { this.paidAt = paidAt; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getPetName() { return petName; }
    public void setPetName(String petName) { this.petName = petName; }

    public String getDoctorName() { return doctorName; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }

    public LocalDateTime getAppointmentDate() { return appointmentDate; }
    public void setAppointmentDate(LocalDateTime appointmentDate) { this.appointmentDate = appointmentDate; }

    public List<InvoiceItem> getItems() { return items; }
    public void setItems(List<InvoiceItem> items) { this.items = items; }

    public String getStatusDisplay() {
        if (status == null) return "";
        switch (status) {
            case PENDING:  return "Chờ thanh toán";
            case PAID:     return "Đã thanh toán";
            case CANCELLED: return "Đã hủy";
            default: return status.name();
        }
    }

    public String getStatusBadgeClass() {
        if (status == null) return "badge-secondary";
        switch (status) {
            case PENDING:  return "badge-warning";
            case PAID:     return "badge-success";
            case CANCELLED: return "badge-danger";
            default: return "badge-secondary";
        }
    }

    public int getEarnedPoints() {
        if (total == null) return 0;
        // 1 point per 10,000 VND
        return total.divide(BigDecimal.valueOf(10000), 0, java.math.RoundingMode.DOWN).intValue();
    }
}
