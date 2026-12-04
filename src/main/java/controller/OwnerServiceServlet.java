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
import model.Field;
import model.User;
import service.FieldService;

/** Chủ sân quản lý dịch vụ đi kèm (nước, bib, bóng, trọng tài...) cho từng sân. */
@WebServlet(name = "OwnerServiceServlet", urlPatterns = {"/owner/services"})
public class OwnerServiceServlet extends HttpServlet {

    private final FieldService fieldService = new FieldService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            int fieldId = Integer.parseInt(request.getParameter("fieldId"));
            Field field = fieldService.getOwnedField(user, fieldId);
            if (field == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy sân.");
                return;
            }
            request.setAttribute("field", field);
            request.setAttribute("lstService", Database.getServiceDao().findByField(fieldId));
            request.setAttribute("title", "Dịch vụ đi kèm");
            request.getRequestDispatcher("/WEB-INF/views/owner/services.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã sân không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String action = request.getParameter("action");
        try {
            int fieldId = Integer.parseInt(request.getParameter("fieldId"));
            Field field = fieldService.getOwnedField(user, fieldId);
            if (field == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy sân.");
                return;
            }
            String error = null;
            if ("create".equals(action)) {
                String name = request.getParameter("name");
                int price = Integer.parseInt(request.getParameter("price"));
                error = fieldService.createService(user, fieldId, name, price);
                if (error == null) {
                    FlashUtil.setSuccess(request, "Đã thêm dịch vụ.");
                }
            } else if ("toggle".equals(action)) {
                int serviceId = Integer.parseInt(request.getParameter("serviceId"));
                error = fieldService.toggleService(user, fieldId, serviceId);
                if (error == null) {
                    FlashUtil.setSuccess(request, "Đã cập nhật dịch vụ.");
                }
            } else {
                error = "Hành động không hợp lệ.";
            }
            if (error != null) {
                FlashUtil.setError(request, error);
            }
            response.sendRedirect(request.getContextPath() + "/owner/services?fieldId=" + fieldId);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Dữ liệu không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
