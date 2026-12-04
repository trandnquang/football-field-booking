package filter;

import data.dao.Database;
import data.utils.Constants;
import data.utils.FlashUtil;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import model.User;

/**
 * Filter đặt mã hóa UTF-8 cho mọi request/response
 * để tiếng Việt có dấu hiển thị và gửi form không bị lỗi font.
 * Đồng thời tự động chuyển Flash Message từ session sang request khi GET trang
 * và nạp số thông báo chưa đọc cho thanh điều hướng.
 */
@WebFilter("/*")
public class EncodingFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        if (request instanceof HttpServletRequest httpRequest) {
            String uri = httpRequest.getRequestURI();
            // Chỉ tiêu thụ flash message và nạp badge thông báo ở các request GET trang
            if ("GET".equalsIgnoreCase(httpRequest.getMethod())
                    && !uri.contains("/assets/")
                    && !uri.contains("/api/")) {
                FlashUtil.consume(httpRequest);
                HttpSession session = httpRequest.getSession(false);
                if (session != null) {
                    User user = (User) session.getAttribute(Constants.SESSION_USER);
                    if (user != null) {
                        try {
                            httpRequest.setAttribute("unreadNotificationCount",
                                    Database.getNotificationDao().countUnread(user.getId()));
                        } catch (SQLException ignored) {
                            // Không làm gián đoạn render trang nếu đếm thông báo lỗi
                        }
                    }
                }
            }
        }
        chain.doFilter(request, response);
    }
}
