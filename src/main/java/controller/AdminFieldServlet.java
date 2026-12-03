package controller;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import model.Field;

/** Admin duyet/tu choi san moi va xem toan bo san. */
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
            request.setAttribute("title", "Quan ly san");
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
            if ("approve".equals(action)) {
                Database.getFieldDao().updateApprovalStatus(fieldId, "APPROVED");
                request.getSession().setAttribute("flashMessage", "Da duyet san.");
            } else if ("reject".equals(action)) {
                Database.getFieldDao().updateApprovalStatus(fieldId, "REJECTED");
                request.getSession().setAttribute("flashMessage", "Da tu choi san.");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("flashError", "Ma san khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.sendRedirect(request.getContextPath() + "/admin/fields");
    }
}
