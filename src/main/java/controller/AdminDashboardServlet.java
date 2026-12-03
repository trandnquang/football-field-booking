package controller;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

/** Tong quan toan nen tang cho Admin. */
@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard"})
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("fieldCount", Database.getFieldDao().findAll().size());
            request.setAttribute("pendingCount", Database.getFieldDao().findByApprovalStatus("PENDING").size());
            request.setAttribute("userCount", Database.getUserDao().findAll().size());
            request.setAttribute("bookingCount", Database.getBookingDao().countAll());
            request.setAttribute("revenue", Database.getBookingDao().sumRevenue());
            request.setAttribute("title", "Quan tri");
            request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
