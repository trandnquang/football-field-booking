package controller;

import data.dao.Database;
import data.utils.Constants;
import data.utils.FlashUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import model.User;
import service.FieldService;

/** Danh sách sân của chủ sân + bật/tắt trạng thái hoạt động. */
@WebServlet(name = "OwnerFieldServlet", urlPatterns = {"/owner/fields"})
public class OwnerFieldServlet extends HttpServlet {

    private final FieldService fieldService = new FieldService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            request.setAttribute("lstField", Database.getFieldDao().findByOwner(user.getId()));
            request.setAttribute("title", "Sân của tôi");
            request.getRequestDispatcher("/WEB-INF/views/owner/fields.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            int fieldId = Integer.parseInt(request.getParameter("fieldId"));
            String status = request.getParameter("status");
            String error = fieldService.updateFieldStatus(user, fieldId, status);
            if (error != null) {
                FlashUtil.setError(request, error);
            } else {
                FlashUtil.setSuccess(request, "Đã cập nhật trạng thái sân.");
            }
            response.sendRedirect(request.getContextPath() + "/owner/fields");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã sân không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
