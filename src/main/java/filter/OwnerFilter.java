package filter;

import data.utils.Constants;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.User;

/** Chi chu san (OWNER) va Admin moi vao duoc khu vuc /owner/*. */
@WebFilter("/owner/*")
public class OwnerFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        HttpSession session = req.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute(Constants.SESSION_USER);
        // AuthFilter da chan truong hop chua dang nhap; o day chi kiem tra vai tro.
        // Nguoi choi thuong van vao duoc trang tao san dau tien de tro thanh chu san.
        String path = req.getServletPath();
        boolean isCreateFirstField = path.startsWith("/owner/fields/form");
        if (user != null && (user.isOwner() || user.isAdmin() || isCreateFirstField)) {
            chain.doFilter(request, response);
        } else {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Trang nay danh cho chu san.");
        }
    }
}
