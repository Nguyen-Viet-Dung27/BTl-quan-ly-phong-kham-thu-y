package com.petcare.filter;

import com.petcare.model.User;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

/**
 * AuthFilter - ensures users are logged in before accessing protected routes.
 * Also enforces role-based access:
 *   /admin/* → ADMIN only
 *   /doctor/* → DOCTOR only
 *   /customer/* → CUSTOMER only
 */
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("loggedUser") : null;

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login?error=session");
            return;
        }

        String uri = req.getRequestURI();
        String ctx = req.getContextPath();

        // Role-based path enforcement
        if (uri.startsWith(ctx + "/admin/") && user.getRole() != User.Role.ADMIN) {
            resp.sendRedirect(ctx + "/error/403");
            return;
        }
        if (uri.startsWith(ctx + "/doctor/") && user.getRole() != User.Role.DOCTOR) {
            resp.sendRedirect(ctx + "/error/403");
            return;
        }
        if (uri.startsWith(ctx + "/customer/") && user.getRole() != User.Role.CUSTOMER) {
            resp.sendRedirect(ctx + "/error/403");
            return;
        }

        // No caching for protected pages
        resp.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);

        chain.doFilter(request, response);
    }

    @Override public void init(FilterConfig fc) {}
    @Override public void destroy() {}
}
