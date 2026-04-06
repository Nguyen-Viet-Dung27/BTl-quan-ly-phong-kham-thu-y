package com.petcare.model;

import java.math.BigDecimal;

/**
 * InvoiceItem - line item in an invoice.
 */
public class InvoiceItem {

    public enum ItemType { CONSULTATION, MEDICINE, SERVICE, OTHER }

    private int id;
    private int invoiceId;
    private ItemType itemType;
    private String description;
    private int quantity;
    private BigDecimal unitPrice;
    private BigDecimal total;

    public InvoiceItem() {}

    public InvoiceItem(ItemType type, String description, int quantity, BigDecimal unitPrice) {
        this.itemType = type;
        this.description = description;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
        this.total = unitPrice.multiply(BigDecimal.valueOf(quantity));
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getInvoiceId() { return invoiceId; }
    public void setInvoiceId(int invoiceId) { this.invoiceId = invoiceId; }

    public ItemType getItemType() { return itemType; }
    public void setItemType(ItemType itemType) { this.itemType = itemType; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public BigDecimal getUnitPrice() { return unitPrice; }
    public void setUnitPrice(BigDecimal unitPrice) { this.unitPrice = unitPrice; }

    public BigDecimal getTotal() { return total; }
    public void setTotal(BigDecimal total) { this.total = total; }

    public String getItemTypeDisplay() {
        if (itemType == null) return "";
        switch (itemType) {
            case CONSULTATION: return "Phí khám";
            case MEDICINE: return "Thuốc";
            case SERVICE: return "Dịch vụ";
            case OTHER: return "Khác";
            default: return itemType.name();
        }
    }
}
