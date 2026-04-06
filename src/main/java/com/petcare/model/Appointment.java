package com.petcare.model;

import java.time.LocalDateTime;
import java.util.Comparator;

/**
 * Appointment model with status-based priority comparator.
 * Priority: WAITING > IN_PROGRESS > COMPLETED > CANCELLED
 */
public class Appointment implements Comparable<Appointment> {

    public enum Status { WAITING, IN_PROGRESS, COMPLETED, CANCELLED }

    private int id;
    private int petId;
    private int doctorId;
    private int customerId;
    private LocalDateTime appointmentDate;
    private String timeSlot;
    private Status status;
    private String reason;
    private String notes;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // Joined fields
    private String petName;
    private String petSpecies;
    private String doctorName;
    private String customerName;
    private String customerPhone;

    public static final Comparator<Appointment> STATUS_COMPARATOR = (a, b) -> {
        int priorityA = getStatusPriority(a.getStatus());
        int priorityB = getStatusPriority(b.getStatus());
        if (priorityA != priorityB) return priorityA - priorityB;
        // Same status: earlier date first
        if (a.getAppointmentDate() != null && b.getAppointmentDate() != null)
            return a.getAppointmentDate().compareTo(b.getAppointmentDate());
        return 0;
    };

    private static int getStatusPriority(Status status) {
        if (status == null) return 99;
        switch (status) {
            case WAITING:     return 1;
            case IN_PROGRESS: return 2;
            case COMPLETED:   return 3;
            case CANCELLED:   return 4;
            default:          return 99;
        }
    }

    @Override
    public int compareTo(Appointment other) {
        return STATUS_COMPARATOR.compare(this, other);
    }

    // Getters and setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getPetId() { return petId; }
    public void setPetId(int petId) { this.petId = petId; }

    public int getDoctorId() { return doctorId; }
    public void setDoctorId(int doctorId) { this.doctorId = doctorId; }

    public int getCustomerId() { return customerId; }
    public void setCustomerId(int customerId) { this.customerId = customerId; }

    public LocalDateTime getAppointmentDate() { return appointmentDate; }
    public void setAppointmentDate(LocalDateTime appointmentDate) { this.appointmentDate = appointmentDate; }

    public String getTimeSlot() { return timeSlot; }
    public void setTimeSlot(String timeSlot) { this.timeSlot = timeSlot; }

    public Status getStatus() { return status; }
    public void setStatus(Status status) { this.status = status; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    public String getPetName() { return petName; }
    public void setPetName(String petName) { this.petName = petName; }

    public String getPetSpecies() { return petSpecies; }
    public void setPetSpecies(String petSpecies) { this.petSpecies = petSpecies; }

    public String getDoctorName() { return doctorName; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getCustomerPhone() { return customerPhone; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }

    public String getStatusDisplay() {
        if (status == null) return "";
        switch (status) {
            case WAITING:     return "Chờ khám";
            case IN_PROGRESS: return "Đang khám";
            case COMPLETED:   return "Hoàn thành";
            case CANCELLED:   return "Đã hủy";
            default:          return status.name();
        }
    }

    public String getStatusBadgeClass() {
        if (status == null) return "badge-secondary";
        switch (status) {
            case WAITING:     return "badge-warning";
            case IN_PROGRESS: return "badge-info";
            case COMPLETED:   return "badge-success";
            case CANCELLED:   return "badge-danger";
            default:          return "badge-secondary";
        }
    }
}
