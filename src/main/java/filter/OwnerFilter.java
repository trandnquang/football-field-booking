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

/**
 * Filter bảo vệ kênh chủ sân (/owner/*):
 * chỉ OWNER và ADMIN được vào. CUSTOMER muốn đăng sân lần đầu
 * vẫn vào được form đăng sân (tài khoản sẽ được nâng lên OWNER khi tạo sân).
 */
@WebFilter("/owner/*")
public class OwnerFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);
        User user = (session == null) ? null
                : (User) session.getAttribute(Constants.SESSION_USER);
        if (user == null) {
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
            return;
        }
        boolean isFieldForm = httpRequest.getRequestURI().endsWith("/owner/fields/form");
        if (user.isOwner() || user.isAdmin() || isFieldForm) {
            chain.doFilter(request, response);
        } else {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Khu vực này dành cho chủ sân.");
        }
    }
}
