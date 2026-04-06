package com.petcare.controller.admin;

import com.petcare.dao.*;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;

public class AdminDashboardServlet extends HttpServlet {

    private final ReportDAO reportDAO = new ReportDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            req.setAttribute("totalAppointments", reportDAO.countTotalAppointments());
            req.setAttribute("appointmentsToday", reportDAO.countAppointmentsToday());
            req.setAttribute("appointmentsMonth", reportDAO.countAppointmentsThisMonth());
            req.setAttribute("totalCustomers",    reportDAO.countTotalCustomers());
            req.setAttribute("totalDoctors",      reportDAO.countTotalDoctors());
            req.setAttribute("totalPets",         reportDAO.countTotalPets());
            req.setAttribute("pendingInvoices",   reportDAO.countPendingInvoices());
            req.setAttribute("revenueToday",      reportDAO.revenueToday());
            req.setAttribute("revenueMonth",      reportDAO.revenueThisMonth());
            req.setAttribute("totalRevenue",      reportDAO.totalRevenue());
            req.setAttribute("returnRate",        reportDAO.returnRate());
            req.setAttribute("appointmentsByStatus", reportDAO.appointmentsByStatus());
            req.setAttribute("topDoctors",        reportDAO.topDoctorsByAppointments(5));
            req.setAttribute("dailyData",         reportDAO.dailyAppointmentsLast7Days());
            req.setAttribute("monthlyRevenue",    reportDAO.monthlyRevenueLast6Months());
            req.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
