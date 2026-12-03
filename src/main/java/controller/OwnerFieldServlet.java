package controller;

import data.dao.Database;
import data.utils.Constants;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import model.Field;
import model.User;

/** Danh sach san cua chu san + bat/tat trang thai bao tri. */
@WebServlet(name = "OwnerFieldServlet", urlPatterns = {"/owner/fields"})
public class OwnerFieldServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            List<Field> lstField = Database.getFieldDao().findByOwner(user.getId());
            request.setAttribute("lstField", lstField);
            request.setAttribute("title", "San cua toi");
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
            Field field = Database.getFieldDao().findById(fieldId);
            if (field != null && (field.getOwnerId() == user.getId() || user.isAdmin())
                    && ("ACTIVE".equals(status) || "MAINTENANCE".equals(status) || "INACTIVE".equals(status))) {
                Database.getFieldDao().updateStatus(fieldId, status);
                request.getSession().setAttribute("flashMessage", "Da cap nhat trang thai san.");
            } else {
                request.getSession().setAttribute("flashError", "Khong cap nhat duoc san nay.");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("flashError", "Ma san khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.sendRedirect(request.getContextPath() + "/owner/fields");
    }
}
