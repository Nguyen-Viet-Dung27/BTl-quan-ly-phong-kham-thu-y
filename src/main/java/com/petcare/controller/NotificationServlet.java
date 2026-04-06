package com.petcare.controller;

import com.petcare.dao.NotificationDAO;
import com.petcare.model.Notification;
import com.petcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class NotificationServlet extends HttpServlet {

    private final NotificationDAO notifDAO = new NotificationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("loggedUser");
        if (user == null) { resp.sendRedirect(req.getContextPath() + "/login"); return; }

        try {
            List<Notification> notifications = notifDAO.findByUser(user.getId());
            req.setAttribute("notifications", notifications);
            req.getRequestDispatcher("/WEB-INF/views/notifications.jsp").forward(req, resp);
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/login");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("loggedUser");
        if (user == null) { resp.sendError(HttpServletResponse.SC_UNAUTHORIZED); return; }

        String action = req.getParameter("action");
        try {
            if ("markRead".equals(action)) {
                String idStr = req.getParameter("id");
                if (idStr != null) notifDAO.markAsRead(Integer.parseInt(idStr));
            } else if ("markAll".equals(action)) {
                notifDAO.markAllAsRead(user.getId());
            }
            resp.sendRedirect(req.getContextPath() + "/notifications");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/notifications");
        }
    }
}
