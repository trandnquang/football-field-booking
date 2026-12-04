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

/**
 * Filter kiểm tra đăng nhập cho các trang cần tài khoản.
 * Chưa đăng nhập -> chuyển sang /login và ghi nhớ trang đích (returnUrl)
 * để đăng nhập xong quay lại đúng chỗ đang xem dở.
 */
@WebFilter({"/booking/*", "/payment", "/payment/mock-confirm", "/my-bookings",
    "/profile", "/owner/*", "/admin/*", "/review/*", "/notifications",
    "/api/chat/confirm-booking"})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false);
        Object user = (session == null) ? null : session.getAttribute(Constants.SESSION_USER);
        if (user == null) {
            // API chatbot xác nhận đặt sân: trả JSON thay vì redirect HTML
            if (httpRequest.getRequestURI().endsWith("/api/chat/confirm-booking")) {
                httpResponse.setContentType("application/json;charset=UTF-8");
                httpResponse.getWriter().print(
                        "{\"success\":false,\"error\":\"Bạn cần đăng nhập để đặt sân.\"}");
                return;
            }
            String uri = httpRequest.getRequestURI().substring(httpRequest.getContextPath().length());
            String query = httpRequest.getQueryString();
            httpRequest.getSession().setAttribute("returnUrl",
                    uri + (query != null ? "?" + query : ""));
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/login");
            return;
        }
        chain.doFilter(request, response);
    }
}
