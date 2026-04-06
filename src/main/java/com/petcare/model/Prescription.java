package com.petcare.model;

import java.math.BigDecimal;

/**
 * Prescription - links a medicine to a medical record.
 */
public class Prescription {

    private int id;
    private int medicalRecordId;
    private int medicineId;
    private int quantity;
    private String dosage;
    private String notes;

    // Joined
    private String medicineName;
    private String medicineUnit;
    private BigDecimal medicinePrice;
    private BigDecimal total; // quantity * price

    public Prescription() {}

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getMedicalRecordId() { return medicalRecordId; }
    public void setMedicalRecordId(int medicalRecordId) { this.medicalRecordId = medicalRecordId; }

    public int getMedicineId() { return medicineId; }
    public void setMedicineId(int medicineId) { this.medicineId = medicineId; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public String getDosage() { return dosage; }
    public void setDosage(String dosage) { this.dosage = dosage; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }

    public String getMedicineName() { return medicineName; }
    public void setMedicineName(String medicineName) { this.medicineName = medicineName; }

    public String getMedicineUnit() { return medicineUnit; }
    public void setMedicineUnit(String medicineUnit) { this.medicineUnit = medicineUnit; }

    public BigDecimal getMedicinePrice() { return medicinePrice; }
    public void setMedicinePrice(BigDecimal medicinePrice) { this.medicinePrice = medicinePrice; }

    public BigDecimal getTotal() {
        if (medicinePrice != null)
            return medicinePrice.multiply(BigDecimal.valueOf(quantity));
        return total != null ? total : BigDecimal.ZERO;
    }
    public void setTotal(BigDecimal total) { this.total = total; }
}
