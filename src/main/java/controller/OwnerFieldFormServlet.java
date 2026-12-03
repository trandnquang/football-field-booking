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
import model.Field;
import model.User;
import service.FieldService;

/**
 * Form tao/sua san cua chu san.
 * Khong co tham so id = tao moi (cho duyet). Co id = sua san cua minh.
 */
@WebServlet(name = "OwnerFieldFormServlet", urlPatterns = {"/owner/fields/form"})
public class OwnerFieldFormServlet extends HttpServlet {

    private final FieldService fieldService = new FieldService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String idParam = request.getParameter("id");
        try {
            if (idParam != null && !idParam.isBlank()) {
                Field field = Database.getFieldDao().findById(Integer.parseInt(idParam));
                if (field == null || (field.getOwnerId() != user.getId() && !user.isAdmin())) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN, "Ban chi sua duoc san cua minh.");
                    return;
                }
                request.setAttribute("field", field);
            }
            request.setAttribute("title", "Thong tin san");
            request.getRequestDispatcher("/WEB-INF/views/owner/field-form.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Ma san khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        Field field = new Field();
        String idParam = request.getParameter("id");
        try {
            field.setId((idParam == null || idParam.isBlank()) ? 0 : Integer.parseInt(idParam));
            field.setName(request.getParameter("name"));
            field.setSize(Integer.parseInt(request.getParameter("size")));
            field.setSurface(request.getParameter("surface"));
            field.setAddress(request.getParameter("address"));
            field.setDistrict(request.getParameter("district"));
            field.setCity(request.getParameter("city"));
            field.setDescription(request.getParameter("description"));
            field.setImageUrl(request.getParameter("imageUrl"));
            field.setPriceNormal(Integer.parseInt(request.getParameter("priceNormal")));
            field.setPricePeak(Integer.parseInt(request.getParameter("pricePeak")));
            String status = request.getParameter("status");
            field.setStatus(status == null || status.isBlank() ? "ACTIVE" : status);

            String error = (field.getId() == 0)
                    ? fieldService.createField(user, field)
                    : fieldService.updateField(user, field);
            if (error != null) {
                request.setAttribute("error", error);
                request.setAttribute("field", field);
                request.getRequestDispatcher("/WEB-INF/views/owner/field-form.jsp").forward(request, response);
                return;
            }
            request.getSession().setAttribute("flashMessage",
                    field.getId() == 0 ? "Da gui san, cho Admin duyet." : "Da cap nhat san.");
            response.sendRedirect(request.getContextPath() + "/owner/fields");
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Gia va loai san phai la so nguyen.");
            request.setAttribute("field", field);
            request.getRequestDispatcher("/WEB-INF/views/owner/field-form.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
