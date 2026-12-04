package data.utils;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

/**
 * Tiện ích Flash Message theo mô hình PRG (Post-Redirect-Get).
 * Lưu thông báo thành công/lỗi vào HttpSession trước khi sendRedirect(),
 * sau đó tự động chuyển sang request attribute và xóa khỏi session
 * ngay khi trang đích được render (chỉ hiển thị đúng 1 lần).
 */
public class FlashUtil {

    public static final String SESSION_SUCCESS = "flashSuccess";
    public static final String SESSION_ERROR = "flashError";

    private FlashUtil() {
    }

    /** Lưu thông báo thành công vào session để hiển thị sau khi redirect. */
    public static void setSuccess(HttpServletRequest request, String message) {
        if (request == null || message == null || message.isBlank()) {
            return;
        }
        request.getSession().setAttribute(SESSION_SUCCESS, message);
    }

    /** Lưu thông báo lỗi vào session để hiển thị sau khi redirect. */
    public static void setError(HttpServletRequest request, String message) {
        if (request == null || message == null || message.isBlank()) {
            return;
        }
        request.getSession().setAttribute(SESSION_ERROR, message);
    }

    /**
     * Đọc flash message từ session (nếu có), đưa vào request attribute
     * ("success" / "error") và xóa ngay khỏi session để tránh hiện lại khi F5.
     */
    public static void consume(HttpServletRequest request) {
        if (request == null) {
            return;
        }
        HttpSession session = request.getSession(false);
        if (session == null) {
            return;
        }
        Object success = session.getAttribute(SESSION_SUCCESS);
        if (success != null) {
            if (request.getAttribute("success") == null) {
                request.setAttribute("success", success);
            }
            session.removeAttribute(SESSION_SUCCESS);
        }
        Object error = session.getAttribute(SESSION_ERROR);
        if (error != null) {
            if (request.getAttribute("error") == null) {
                request.setAttribute("error", error);
            }
            session.removeAttribute(SESSION_ERROR);
        }
    }
}

