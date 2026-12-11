package controller;

import data.dao.Database;
import data.utils.Constants;
import data.utils.FlashUtil;
import data.utils.LocationUtil;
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

/** Form tạo/sửa sân của chủ sân. Sân mới ở trạng thái chờ Admin duyệt. */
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
                Field field = fieldService.getOwnedField(user, Integer.parseInt(idParam));
                if (field == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy sân.");
                    return;
                }
                request.setAttribute("field", field);
                request.setAttribute("title", "Sửa sân");
            } else {
                request.setAttribute("title", "Đăng sân mới");
            }
            request.setAttribute("cityDistrictMap", LocationUtil.getCityDistrictMap());
            request.setAttribute("cityDistrictJson", LocationUtil.getCityDistrictJson());
            request.getRequestDispatcher("/WEB-INF/views/owner/field-form.jsp").forward(request, response);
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
        Field field = new Field();
        String idParam = request.getParameter("id");
        field.setName(request.getParameter("name"));
        field.setSurface(request.getParameter("surface"));
        field.setAddress(request.getParameter("address"));
        field.setDistrict(request.getParameter("district"));
        field.setCity(request.getParameter("city"));
        field.setDescription(request.getParameter("description"));
        field.setImageUrl(request.getParameter("imageUrl"));
        field.setStatus(request.getParameter("status") == null ? "ACTIVE" : request.getParameter("status"));
        try {
            field.setSize(Integer.parseInt(request.getParameter("size")));
            field.setPriceNormal(Integer.parseInt(request.getParameter("priceNormal")));
            field.setPricePeak(Integer.parseInt(request.getParameter("pricePeak")));
            field.setLatitude(parseDoubleOrNull(request.getParameter("latitude")));
            field.setLongitude(parseDoubleOrNull(request.getParameter("longitude")));

            String error;
            if (idParam != null && !idParam.isBlank()) {
                field.setId(Integer.parseInt(idParam));
                error = fieldService.updateField(user, field);
            } else {
                error = fieldService.createField(user, field);
            }
            if (error != null) {
                request.setAttribute("error", error);
                request.setAttribute("field", field);
                request.setAttribute("title", "Đăng sân mới");
                request.setAttribute("cityDistrictMap", LocationUtil.getCityDistrictMap());
            request.setAttribute("cityDistrictJson", LocationUtil.getCityDistrictJson());
            request.getRequestDispatcher("/WEB-INF/views/owner/field-form.jsp").forward(request, response);
                return;
            }
            FlashUtil.setSuccess(request,
                    "Đã lưu sân. Sân mới cần Admin duyệt trước khi hiện công khai.");
            response.sendRedirect(request.getContextPath() + "/owner/fields");
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Số liệu nhập vào không hợp lệ.");
            request.setAttribute("field", field);
            request.setAttribute("title", (idParam != null && !idParam.isBlank()) ? "Sửa sân" : "Đăng sân mới");
            request.setAttribute("cityDistrictMap", LocationUtil.getCityDistrictMap());
            request.setAttribute("cityDistrictJson", LocationUtil.getCityDistrictJson());
            request.getRequestDispatcher("/WEB-INF/views/owner/field-form.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    private Double parseDoubleOrNull(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return Double.parseDouble(value.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
