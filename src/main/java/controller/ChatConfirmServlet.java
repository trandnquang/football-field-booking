package controller;

import com.google.gson.Gson;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import data.utils.Constants;
import data.utils.DateTimeUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.sql.Time;
import java.util.stream.Collectors;
import model.Booking;
import model.User;
import service.BookingService;
import service.ChatService;

/**
 * Xác nhận đề xuất đặt sân từ chatbot: POST /api/chat/confirm-booking {token}.
 *
 * Đây là bước "người dùng bấm nút" bắt buộc: model AI không bao giờ tự tạo lịch.
 * Server lấy đề xuất đã lưu trong session, đối chiếu token, rồi gọi
 * BookingService.createBooking để kiểm tra lại toàn bộ (trùng lịch, giá...)
 * trước khi ghi DB. Trả về {success, bookingId, bookingCode} hoặc {success:false, error}.
 */
@WebServlet(name = "ChatConfirmServlet", urlPatterns = {"/api/chat/confirm-booking"})
public class ChatConfirmServlet extends HttpServlet {

    private final BookingService bookingService = new BookingService();
    private final Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute(Constants.SESSION_USER);
        JsonObject out = new JsonObject();

        if (user == null) {
            out.addProperty("success", false);
            out.addProperty("error", "Bạn cần đăng nhập để đặt sân.");
            response.getWriter().print(gson.toJson(out));
            return;
        }

        String body;
        try (BufferedReader reader = request.getReader()) {
            body = reader.lines().collect(Collectors.joining());
        }
        String token = null;
        try {
            JsonObject json = JsonParser.parseString(body).getAsJsonObject();
            token = json.has("token") ? json.get("token").getAsString() : null;
        } catch (Exception ignored) {
            // token vẫn null -> báo lỗi bên dưới
        }

        ChatService.BookingProposal proposal =
                (ChatService.BookingProposal) session.getAttribute(Constants.SESSION_CHAT_PROPOSAL);
        if (proposal == null || token == null || !token.equals(proposal.token)) {
            out.addProperty("success", false);
            out.addProperty("error", "Đề xuất đã hết hạn. Hãy hỏi chatbot lại nhé.");
            response.getWriter().print(gson.toJson(out));
            return;
        }

        try {
            Date date = DateTimeUtil.parseDate(proposal.date);
            Time start = DateTimeUtil.parseTime(proposal.startTime);
            Time end = DateTimeUtil.parseTime(proposal.endTime);
            Booking booking = bookingService.createBooking(user, proposal.fieldId,
                    date, start, end, "Đặt qua chatbot Kèo Sân", null);
            session.removeAttribute(Constants.SESSION_CHAT_PROPOSAL);
            out.addProperty("success", true);
            out.addProperty("bookingId", booking.getId());
            out.addProperty("bookingCode", booking.getBookingCode());
            out.addProperty("totalPrice", booking.getTotalPrice());
        } catch (IllegalArgumentException e) {
            out.addProperty("success", false);
            out.addProperty("error", e.getMessage());
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.getWriter().print(gson.toJson(out));
    }
}
