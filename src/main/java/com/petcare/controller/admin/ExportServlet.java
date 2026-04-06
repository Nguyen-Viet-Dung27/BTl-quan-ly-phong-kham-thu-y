package com.petcare.controller.admin;

import com.petcare.dao.InvoiceDAO;
import com.petcare.dao.ReportDAO;
import com.petcare.model.Invoice;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import com.itextpdf.text.*;
import com.itextpdf.text.Font;
import com.itextpdf.text.pdf.*;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class ExportServlet extends HttpServlet {

    private final ReportDAO reportDAO = new ReportDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String type = req.getParameter("type");
        String format = req.getParameter("format");
        try {
            if ("excel".equals(format)) exportExcel(req, resp, type);
            else if ("pdf".equals(format)) exportPdf(req, resp, type);
            else { resp.sendError(400, "Unknown format"); }
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    private void exportExcel(HttpServletRequest req, HttpServletResponse resp, String type) throws Exception {
        try (Workbook wb = new XSSFWorkbook()) {
            Sheet sheet = wb.createSheet("PetCare Report");

            CellStyle header = wb.createCellStyle();
            org.apache.poi.ss.usermodel.Font font = wb.createFont();
            font.setBold(true);
            header.setFont(font);
            header.setFillForegroundColor(IndexedColors.LIGHT_BLUE.getIndex());
            header.setFillPattern(FillPatternType.SOLID_FOREGROUND);

            if ("invoices".equals(type)) {
                Row h = sheet.createRow(0);
                String[] cols = {"ID", "Khách hàng", "Thú cưng", "Bác sĩ", "Tổng tiền", "Trạng thái", "Ngày tạo"};
                for (int i = 0; i < cols.length; i++) createCell(h, i, cols[i], header);
                List<Invoice> invoices = invoiceDAO.findAll();
                int row = 1;
                for (Invoice inv : invoices) {
                    Row r = sheet.createRow(row++);
                    createCell(r, 0, String.valueOf(inv.getId()), null);
                    createCell(r, 1, inv.getCustomerName(), null);
                    createCell(r, 2, inv.getPetName(), null);
                    createCell(r, 3, inv.getDoctorName(), null);
                    createCell(r, 4, inv.getTotal() != null ? inv.getTotal().toString() : "0", null);
                    createCell(r, 5, inv.getStatusDisplay(), null);
                    createCell(r, 6, inv.getCreatedAt() != null ? inv.getCreatedAt().toString() : "", null);
                }
            } else {
                Row h = sheet.createRow(0);
                createCell(h, 0, "Thống kê", header);
                createCell(h, 1, "Giá trị", header);
                int row = 1;
                createDataRow(sheet, row++, "Tổng lịch hẹn", String.valueOf(reportDAO.countTotalAppointments()));
                createDataRow(sheet, row++, "Lịch hẹn hôm nay", String.valueOf(reportDAO.countAppointmentsToday()));
                createDataRow(sheet, row++, "Doanh thu tháng", reportDAO.revenueThisMonth().toString());
                createDataRow(sheet, row++, "Tổng doanh thu", reportDAO.totalRevenue().toString());
                createDataRow(sheet, row++, "Tỷ lệ quay lại", String.format("%.1f%%", reportDAO.returnRate()));
            }

            for (int i = 0; i < 7; i++) sheet.autoSizeColumn(i);

            resp.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
            resp.setHeader("Content-Disposition", "attachment; filename=\"petcare_report.xlsx\"");
            wb.write(resp.getOutputStream());
        }
    }

    private void exportPdf(HttpServletRequest req, HttpServletResponse resp, String type) throws Exception {
        Document doc = new Document();
        resp.setContentType("application/pdf");
        resp.setHeader("Content-Disposition", "attachment; filename=\"petcare_report.pdf\"");
        PdfWriter.getInstance(doc, resp.getOutputStream());
        doc.open();

        Font titleFont = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD);
        Font boldFont = new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD);
        Font normalFont = new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL);

        doc.add(new Paragraph("PetCare - Bao Cao Thong Ke", titleFont));
        doc.add(new Paragraph("Ngay xuat: " + java.time.LocalDate.now(), normalFont));
        doc.add(new Paragraph(" "));

        PdfPTable table = new PdfPTable(2);
        table.setWidthPercentage(100);
        addPdfCell(table, "Chi so", boldFont, BaseColor.LIGHT_GRAY);
        addPdfCell(table, "Gia tri", boldFont, BaseColor.LIGHT_GRAY);
        addPdfRow(table, "Tong lich hen", String.valueOf(reportDAO.countTotalAppointments()), normalFont);
        addPdfRow(table, "Lich hen hom nay", String.valueOf(reportDAO.countAppointmentsToday()), normalFont);
        addPdfRow(table, "Doanh thu thang", reportDAO.revenueThisMonth().toString(), normalFont);
        addPdfRow(table, "Tong doanh thu", reportDAO.totalRevenue().toString(), normalFont);
        addPdfRow(table, "Ty le quay lai", String.format("%.1f%%", reportDAO.returnRate()), normalFont);
        doc.add(table);
        doc.close();
    }

    private void createCell(Row row, int col, String value, CellStyle style) {
        Cell cell = row.createCell(col);
        cell.setCellValue(value);
        if (style != null) cell.setCellStyle(style);
    }

    private void createDataRow(Sheet sheet, int rowNum, String label, String value) {
        Row r = sheet.createRow(rowNum);
        r.createCell(0).setCellValue(label);
        r.createCell(1).setCellValue(value);
    }

    private void addPdfCell(PdfPTable table, String text, Font font, BaseColor bg) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setBackgroundColor(bg);
        cell.setPadding(5);
        table.addCell(cell);
    }

    private void addPdfRow(PdfPTable table, String label, String value, Font font) {
        table.addCell(new Phrase(label, font));
        table.addCell(new Phrase(value, font));
    }
}
