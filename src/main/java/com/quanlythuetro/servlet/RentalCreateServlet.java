package com.quanlythuetro.servlet;

import com.quanlythuetro.dao.PaymentMethodDAO;
import com.quanlythuetro.dao.RentalRoomDAO;
import com.quanlythuetro.util.RentalValidator;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Collections;

@WebServlet(name = "RentalCreateServlet", urlPatterns = {"/rentals/create"})
public class RentalCreateServlet extends HttpServlet {
    private final RentalRoomDAO rentalRoomDAO = new RentalRoomDAO();
    private final PaymentMethodDAO paymentMethodDAO = new PaymentMethodDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String tenantName = req.getParameter("tenantName");
        String phoneNumber = req.getParameter("phoneNumber");
        String startDate = req.getParameter("startDate");
        String paymentMethodId = req.getParameter("paymentMethodId");
        String note = req.getParameter("note");
        String keyword = req.getParameter("keyword");
        String trimmedKeyword = keyword == null ? "" : keyword.trim();

        try {
            RentalValidator.ValidationResult result = RentalValidator.validate(
                    tenantName, phoneNumber, startDate, paymentMethodId, note, paymentMethodDAO
            );

            if (!result.isValid()) {
                req.setAttribute("errors", result.getErrors());
                req.setAttribute("oldTenantName", tenantName == null ? "" : tenantName);
                req.setAttribute("oldPhoneNumber", phoneNumber == null ? "" : phoneNumber);
                req.setAttribute("oldStartDate", startDate == null ? "" : startDate);
                req.setAttribute("oldPaymentMethodId", paymentMethodId == null ? "" : paymentMethodId);
                req.setAttribute("oldNote", note == null ? "" : note);
                req.setAttribute("openCreateModal", Boolean.TRUE);
                req.setAttribute("keyword", trimmedKeyword);
                req.setAttribute("rooms", rentalRoomDAO.findAll(trimmedKeyword));
                req.setAttribute("paymentMethods", paymentMethodDAO.findAll());
                req.getRequestDispatcher("/WEB-INF/views/rental-list.jsp").forward(req, resp);
                return;
            }

            int generatedId = rentalRoomDAO.insert(result.getValidRoom());
            req.getSession().setAttribute(
                    "flashSuccess",
                    "Đã thêm mới phòng trọ " + String.format("PT-%03d", generatedId) + " thành công."
            );
            resp.sendRedirect(req.getContextPath() + "/rentals");
        } catch (SQLException e) {
            req.setAttribute("errorMessage", "Lỗi khi lưu thông tin thuê trọ: " + e.getMessage());
            req.setAttribute("oldTenantName", tenantName == null ? "" : tenantName);
            req.setAttribute("oldPhoneNumber", phoneNumber == null ? "" : phoneNumber);
            req.setAttribute("oldStartDate", startDate == null ? "" : startDate);
            req.setAttribute("oldPaymentMethodId", paymentMethodId == null ? "" : paymentMethodId);
            req.setAttribute("oldNote", note == null ? "" : note);
            req.setAttribute("openCreateModal", Boolean.TRUE);
            req.setAttribute("keyword", trimmedKeyword);
            try {
                req.setAttribute("rooms", rentalRoomDAO.findAll(trimmedKeyword));
                req.setAttribute("paymentMethods", paymentMethodDAO.findAll());
            } catch (SQLException ignored) {
                req.setAttribute("rooms", Collections.emptyList());
                req.setAttribute("paymentMethods", Collections.emptyList());
            }
            req.getRequestDispatcher("/WEB-INF/views/rental-list.jsp").forward(req, resp);
        }
    }
}
