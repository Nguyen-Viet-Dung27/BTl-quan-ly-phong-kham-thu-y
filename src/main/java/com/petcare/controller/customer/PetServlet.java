package com.petcare.controller.customer;

import com.petcare.dao.PetDAO;
import com.petcare.model.Pet;
import com.petcare.model.User;


import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

public class PetServlet extends HttpServlet {

    private final PetDAO petDAO = new PetDAO();


    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User customer = (User) req.getSession().getAttribute("loggedUser");
        try {
            String action = req.getParameter("action");
            if ("edit".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                Pet pet = petDAO.findById(id);
                if (pet != null && pet.getOwnerId() == customer.getId())
                    req.setAttribute("editPet", pet);
            }
            List<Pet> pets = petDAO.findByOwner(customer.getId());
            req.setAttribute("pets", pets);
            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            req.getRequestDispatcher("/WEB-INF/views/customer/pets.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User customer = (User) req.getSession().getAttribute("loggedUser");
        String action = req.getParameter("action");
        try {
            if ("create".equals(action)) {
                Pet pet = buildPet(req, customer.getId());
                petDAO.insert(pet);
                req.getSession().setAttribute("success", "Đã thêm thú cưng!");
            } else if ("update".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                Pet pet = petDAO.findById(id);
                if (pet != null && pet.getOwnerId() == customer.getId()) {
                    updatePet(pet, req);
                    petDAO.update(pet);
                    req.getSession().setAttribute("success", "Đã cập nhật thú cưng!");
                }
            } else if ("delete".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                Pet pet = petDAO.findById(id);
                if (pet != null && pet.getOwnerId() == customer.getId()) {
                    petDAO.delete(id);
                    req.getSession().setAttribute("success", "Đã xóa thú cưng!");
                }
            }
            resp.sendRedirect(req.getContextPath() + "/customer/pets");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }

    private Pet buildPet(HttpServletRequest req, int ownerId) {
        Pet pet = new Pet();
        pet.setOwnerId(ownerId);
        updatePet(pet, req);
        return pet;
    }

    private void updatePet(Pet pet, HttpServletRequest req) {
        pet.setName(req.getParameter("name"));
        pet.setSpecies(req.getParameter("species"));
        pet.setBreed(req.getParameter("breed"));
        try { pet.setAge(Integer.parseInt(req.getParameter("age"))); } catch (Exception e) { pet.setAge(0); }
        try { pet.setWeight(new BigDecimal(req.getParameter("weight"))); } catch (Exception e) {}
        pet.setNotes(req.getParameter("notes"));
    }
}
