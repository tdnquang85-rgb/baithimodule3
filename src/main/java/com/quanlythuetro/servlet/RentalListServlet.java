package com.quanlythuetro.servlet;

import com.quanlythuetro.dao.PaymentMethodDAO;
import com.quanlythuetro.dao.RentalRoomDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Collections;

@WebServlet(name = "RentalListServlet", urlPatterns = {"/rentals"})
public class RentalListServlet extends HttpServlet {
    private final RentalRoomDAO rentalRoomDAO = new RentalRoomDAO();
    private final PaymentMethodDAO paymentMethodDAO = new PaymentMethodDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String keyword = req.getParameter("keyword");
        String trimmedKeyword = keyword == null ? "" : keyword.trim();

        HttpSession session = req.getSession(false);
        if (session != null) {
            Object flashSuccess = session.getAttribute("flashSuccess");
            if (flashSuccess != null) {
                req.setAttribute("successMessage", flashSuccess.toString());
                session.removeAttribute("flashSuccess");
            }
            Object flashError = session.getAttribute("flashError");
            if (flashError != null) {
                req.setAttribute("errorMessage", flashError.toString());
                session.removeAttribute("flashError");
            }
        }

        req.setAttribute("keyword", trimmedKeyword);
        try {
            req.setAttribute("rooms", rentalRoomDAO.findAll(trimmedKeyword));
            req.setAttribute("paymentMethods", paymentMethodDAO.findAll());
        } catch (SQLException e) {
            req.setAttribute("rooms", Collections.emptyList());
            req.setAttribute("paymentMethods", Collections.emptyList());
            req.setAttribute("errorMessage", "Không thể kết nối cơ sở dữ liệu: " + e.getMessage());
        }

        req.getRequestDispatcher("/WEB-INF/views/rental-list.jsp").forward(req, resp);
    }
}
