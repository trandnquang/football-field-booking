package controller;

import data.dao.Database;
import data.utils.FlashUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import model.Field;
import model.Notification;

/** Admin duyệt/từ chối sân mới (kèm lý do từ chối gửi thông báo cho chủ sân) và xem toàn bộ sân. */
@WebServlet(name = "AdminFieldServlet", urlPatterns = {"/admin/fields"})
public class AdminFieldServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Field> lstPending = Database.getFieldDao().findByApprovalStatus("PENDING");
            List<Field> lstField = Database.getFieldDao().findAll();
            request.setAttribute("lstPending", lstPending);
            request.setAttribute("lstField", lstField);
            request.setAttribute("title", "Quản lý sân");
            request.getRequestDispatcher("/WEB-INF/views/admin/fields.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int fieldId = Integer.parseInt(request.getParameter("fieldId"));
            String action = request.getParameter("action");
            Field field = Database.getFieldDao().findById(fieldId);
            if (field == null) {
                FlashUtil.setError(request, "Không tìm thấy sân.");
                response.sendRedirect(request.getContextPath() + "/admin/fields");
                return;
            }
            if ("approve".equals(action)) {
                Database.getFieldDao().updateApprovalStatus(fieldId, "APPROVED");
                Database.getNotificationDao().insert(new Notification(field.getOwnerId(),
                        "Sân đã được duyệt",
                        "Sân \"" + field.getName() + "\" đã được Admin duyệt và hiển thị công khai."));
                FlashUtil.setSuccess(request, "Đã duyệt sân.");
            } else if ("reject".equals(action)) {
                String reason = request.getParameter("rejectReason");
                String reasonText = (reason != null && !reason.isBlank()) ? reason.trim() : "Thông tin chưa đạt yêu cầu.";
                Database.getFieldDao().updateApprovalStatus(fieldId, "REJECTED");
                Database.getNotificationDao().insert(new Notification(field.getOwnerId(),
                        "Sân chưa được duyệt",
                        "Sân \"" + field.getName() + "\" bị từ chối. Lý do: " + reasonText));
                FlashUtil.setSuccess(request, "Đã từ chối sân và gửi lý do tới chủ sân.");
            }
            response.sendRedirect(request.getContextPath() + "/admin/fields");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã sân không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
