package com.quanlythuetro.servlet;

import com.quanlythuetro.dao.RentalRoomDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "RentalDeleteServlet", urlPatterns = {"/rentals/delete"})
public class RentalDeleteServlet extends HttpServlet {
    private final RentalRoomDAO rentalRoomDAO = new RentalRoomDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");

        String[] rawIds = req.getParameterValues("roomIds");
        String keyword = req.getParameter("keyword");
        String trimmedKeyword = keyword == null ? "" : keyword.trim();

        List<Integer> idsToDelete = new ArrayList<>();
        if (rawIds != null) {
            for (String rawId : rawIds) {
                if (rawId != null && !rawId.trim().isEmpty()) {
                    try {
                        idsToDelete.add(Integer.parseInt(rawId.trim()));
                    } catch (NumberFormatException ignored) {
                    }
                }
            }
        }

        if (idsToDelete.isEmpty()) {
            req.getSession().setAttribute("flashError", "Vui lòng chọn ít nhất một thông tin thuê trọ để xóa.");
        } else {
            try {
                int deletedCount = rentalRoomDAO.deleteByIds(idsToDelete);
                if (deletedCount > 0) {
                    req.getSession().setAttribute(
                            "flashSuccess",
                            "Đã xóa " + deletedCount + " thông tin thuê trọ thành công."
                    );
                } else {
                    req.getSession().setAttribute("flashError", "Không tìm thấy thông tin thuê trọ để xóa.");
                }
            } catch (SQLException e) {
                req.getSession().setAttribute("flashError", "Lỗi khi xóa thông tin thuê trọ: " + e.getMessage());
            }
        }

        resp.sendRedirect(req.getContextPath() + "/rentals");
    }
}
