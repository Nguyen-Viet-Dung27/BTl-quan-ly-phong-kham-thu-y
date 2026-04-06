package com.petcare.controller.admin;

import com.petcare.dao.InvoiceDAO;
import com.petcare.dao.NotificationDAO;
import com.petcare.dao.UserDAO;
import com.petcare.model.*;
import com.petcare.util.PaginationUtil;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

public class AdminInvoiceServlet extends HttpServlet {

    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final NotificationDAO notifDAO = new NotificationDAO();
    private final UserDAO userDAO = new UserDAO();
    private static final int PAGE_SIZE = 10;
    private static final int POINTS_PER_10K = 1; // 1 point per 10,000 VND

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            String idStr = req.getParameter("id");
            if (idStr != null) {
                Invoice inv = invoiceDAO.findById(Integer.parseInt(idStr));
                req.setAttribute("invoice", inv);
                req.getRequestDispatcher("/WEB-INF/views/common/invoice_detail.jsp").forward(req, resp);
                return;
            }

            int page = PaginationUtil.parsePage(req.getParameter("page"));
            int total = invoiceDAO.countAll();
            PaginationUtil pagination = new PaginationUtil(page, PAGE_SIZE, total);
            List<Invoice> invoices = invoiceDAO.findPaginated(pagination.getOffset(), PAGE_SIZE);
            req.setAttribute("invoices", invoices);
            req.setAttribute("pagination", pagination);

            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            req.getRequestDispatcher("/WEB-INF/views/admin/invoices.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            int invoiceId = Integer.parseInt(req.getParameter("invoiceId"));
            Invoice inv = invoiceDAO.findById(invoiceId);

            if ("pay".equals(action) && inv != null) {
                String payMethod = req.getParameter("paymentMethod");
                int pointsUsed = parseInt(req.getParameter("pointsUsed"), 0);
                BigDecimal discountFromPoints = BigDecimal.valueOf(pointsUsed * 1000L); // 1 point = 1000 VND

                invoiceDAO.markAsPaid(invoiceId, payMethod, pointsUsed, discountFromPoints);

                // Deduct used points & add earned points
                if (pointsUsed > 0) userDAO.updateLoyaltyPoints(inv.getCustomerId(), -pointsUsed);
                int earned = inv.getEarnedPoints();
                if (earned > 0) {
                    userDAO.updateLoyaltyPoints(inv.getCustomerId(), earned);
                    Notification n = new Notification(inv.getCustomerId(), "Tích điểm thưởng",
                        "Bạn đã tích được " + earned + " điểm từ hóa đơn #" + invoiceId,
                        Notification.Type.INVOICE, "/customer/invoices");
                    notifDAO.insert(n);
                }

                Notification n2 = new Notification(inv.getCustomerId(), "Thanh toán thành công",
                    String.format("Hóa đơn #%d đã thanh toán: %,.0fđ", invoiceId, inv.getTotal().doubleValue()),
                    Notification.Type.INVOICE, "/customer/invoices");
                notifDAO.insert(n2);
                req.getSession().setAttribute("success", "Thanh toán thành công!");
            }
            resp.sendRedirect(req.getContextPath() + "/admin/invoices");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
