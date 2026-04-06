package com.petcare.controller.admin;

import com.petcare.dao.MedicineDAO;
import com.petcare.model.Medicine;
import com.petcare.util.PaginationUtil;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

public class MedicineServlet extends HttpServlet {

    private final MedicineDAO medicineDAO = new MedicineDAO();
    private static final int PAGE_SIZE = 10;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            String action = req.getParameter("action");
            if ("edit".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                req.setAttribute("editMedicine", medicineDAO.findById(id));
            }
            int page = PaginationUtil.parsePage(req.getParameter("page"));
            int total = medicineDAO.count();
            PaginationUtil pagination = new PaginationUtil(page, PAGE_SIZE, total);
            List<Medicine> medicines = medicineDAO.findPaginated(pagination.getOffset(), PAGE_SIZE);
            req.setAttribute("medicines", medicines);
            req.setAttribute("pagination", pagination);
            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            req.getRequestDispatcher("/WEB-INF/views/admin/medicines.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        try {
            if ("create".equals(action)) {
                Medicine m = buildMedicine(req);
                medicineDAO.insert(m);
                req.getSession().setAttribute("success", "Đã thêm thuốc mới!");
            } else if ("update".equals(action)) {
                Medicine m = buildMedicine(req);
                m.setId(Integer.parseInt(req.getParameter("id")));
                medicineDAO.update(m);
                req.getSession().setAttribute("success", "Đã cập nhật thuốc!");
            } else if ("delete".equals(action)) {
                medicineDAO.delete(Integer.parseInt(req.getParameter("id")));
                req.getSession().setAttribute("success", "Đã xóa thuốc!");
            }
            resp.sendRedirect(req.getContextPath() + "/admin/medicines");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }

    private Medicine buildMedicine(HttpServletRequest req) {
        Medicine m = new Medicine();
        m.setName(req.getParameter("name"));
        m.setUnit(req.getParameter("unit"));
        m.setPricePerUnit(new BigDecimal(req.getParameter("pricePerUnit")));
        m.setStockQuantity(Integer.parseInt(req.getParameter("stockQuantity")));
        m.setDescription(req.getParameter("description"));
        m.setCategory(req.getParameter("category"));
        m.setActive(true);
        return m;
    }
}
