package com.petcare.controller;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;

public class StaticPageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String uri = req.getRequestURI();
        String view;

        if (uri.contains("/about"))        view = "/WEB-INF/views/static/about.jsp";
        else if (uri.contains("/doctors-list")) {
            try {
                java.util.List<com.petcare.model.User> doctors = new com.petcare.dao.UserDAO().findByRole(com.petcare.model.User.Role.DOCTOR);
                req.setAttribute("doctors", doctors);
            } catch (Exception e) {
                e.printStackTrace();
            }
            view = "/WEB-INF/views/static/doctors.jsp";
        }
        else if (uri.contains("/policy"))  view = "/WEB-INF/views/static/policy.jsp";
        else if (uri.contains("/contact")) view = "/WEB-INF/views/static/contact.jsp";
        else { resp.sendError(404); return; }

        req.getRequestDispatcher(view).forward(req, resp);
    }
}
