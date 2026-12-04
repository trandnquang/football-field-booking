package controller;

import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import config.AppConfig;
import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.sql.SQLException;
import java.util.stream.Collectors;
import model.Booking;
import model.Payment;

/**
 * Webhook IPN của SePay Sandbox: SePay gọi POST về đây khi có tiền vào tài khoản.
 *
 * Nội dung SePay gửi (JSON) gồm: id (mã giao dịch), transferAmount (số tiền),
 * content (nội dung chuyển khoản — mình quy ước chứa mã lịch SANxxxx),
 * transferType ("in" = tiền vào).
 *
 * Xử lý an toàn:
 *  - Nếu đã cấu hình SEPAY_API_KEY, kiểm tra header Authorization: Apikey <key>.
 *  - Chống trùng: transaction_id UNIQUE trong DB; IPN gửi lại nhiều lần
 *    vẫn chỉ ghi nhận thanh toán đúng 1 lần (idempotent).
 *  - Chỉ xác nhận khi số tiền >= số tiền phải trả của lịch.
 */
@WebServlet(name = "SePayIpnServlet", urlPatterns = {"/payment/sepay-ipn"})
public class SePayIpnServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        // 1. Xác thực API key nếu đã cấu hình
        String expectedKey = AppConfig.getSepayApiKey();
        if (expectedKey != null) {
            String auth = request.getHeader("Authorization");
            if (auth == null || !auth.equals("Apikey " + expectedKey)) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                response.getWriter().print("{\"success\":false,\"message\":\"Sai API key\"}");
                return;
            }
        }

        // 2. Đọc JSON SePay gửi
        String body;
        try (BufferedReader reader = request.getReader()) {
            body = reader.lines().collect(Collectors.joining());
        }
        JsonObject json;
        try {
            json = JsonParser.parseString(body).getAsJsonObject();
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().print("{\"success\":false,\"message\":\"JSON không hợp lệ\"}");
            return;
        }
        String transactionId = json.has("id") ? json.get("id").getAsString() : null;
        long amount = json.has("transferAmount") ? json.get("transferAmount").getAsLong() : 0;
        String content = json.has("content") ? json.get("content").getAsString() : "";
        String transferType = json.has("transferType") ? json.get("transferType").getAsString() : "in";

        try {
            // 3. Chống trùng: giao dịch này đã xử lý rồi thì trả success luôn
            if (transactionId != null
                    && Database.getPaymentDao().findByTransactionId(transactionId) != null) {
                response.getWriter().print("{\"success\":true,\"message\":\"Đã xử lý trước đó\"}");
                return;
            }
            if (!"in".equals(transferType)) {
                response.getWriter().print("{\"success\":true,\"message\":\"Bỏ qua giao dịch tiền ra\"}");
                return;
            }
            // 4. Tìm mã lịch trong nội dung chuyển khoản (dạng SAN1024)
            String bookingCode = extractBookingCode(content);
            if (bookingCode == null) {
                response.getWriter().print("{\"success\":false,\"message\":\"Không tìm thấy mã lịch trong nội dung\"}");
                return;
            }
            Booking booking = findByCode(bookingCode);
            if (booking == null) {
                response.getWriter().print("{\"success\":false,\"message\":\"Không tìm thấy lịch\"}");
                return;
            }
            Payment payment = Database.getPaymentDao().findByBookingId(booking.getId());
            if (payment == null || "PAID".equals(payment.getStatus())) {
                response.getWriter().print("{\"success\":true,\"message\":\"Lịch đã thanh toán\"}");
                return;
            }
            if (amount < payment.getAmount()) {
                response.getWriter().print("{\"success\":false,\"message\":\"Số tiền chưa đủ\"}");
                return;
            }
            // 5. Ghi nhận thanh toán + xác nhận lịch trong cùng 1 transaction
            Database.getBookingDao().confirmPaymentTransactional(
                    booking.getId(),
                    payment.getId(),
                    transactionId != null ? transactionId : "SEPAY" + System.currentTimeMillis());
            response.getWriter().print("{\"success\":true,\"message\":\"Đã xác nhận thanh toán\"}");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    /** Tìm mã lịch dạng SAN + số trong nội dung chuyển khoản. */
    private String extractBookingCode(String content) {
        if (content == null) {
            return null;
        }
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("SAN\\d+")
                .matcher(content.toUpperCase());
        return m.find() ? m.group() : null;
    }

    /** Tìm lịch theo mã đặt (quét danh sách — đủ dùng cho quy mô đồ án). */
    private Booking findByCode(String code) throws SQLException {
        for (Booking b : Database.getBookingDao().findAll()) {
            if (code.equals(b.getBookingCode())) {
                return b;
            }
        }
        return null;
    }
}
