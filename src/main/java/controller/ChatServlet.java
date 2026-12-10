package controller;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import data.utils.Constants;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;
import model.Field;
import model.User;
import service.ChatService;

/**
 * API chatbot: POST /api/chat với JSON {message, history:[[role,text],...]}.
 * Trả về {reply, mode, suggestions, fieldCards:[...], proposal:{...}|null}.
 *
 * Giới hạn tần suất: tối đa 20 tin nhắn/giờ cho mỗi session (lưu mốc thời gian
 * trong session). Đề xuất đặt sân (nếu có) được lưu vào session để
 * ChatConfirmServlet dùng khi người dùng bấm "Xác nhận đặt".
 */
@WebServlet(name = "ChatServlet", urlPatterns = {"/api/chat"})
public class ChatServlet extends HttpServlet {

    private final ChatService chatService = new ChatService();
    private final Gson gson = new Gson();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute(Constants.SESSION_USER);

        // Đọc body JSON
        String body;
        try (BufferedReader reader = request.getReader()) {
            body = reader.lines().collect(Collectors.joining());
        }
        JsonObject json;
        try {
            json = JsonParser.parseString(body).getAsJsonObject();
        } catch (Exception e) {
            response.getWriter().print("{\"reply\":\"Tin nhắn không hợp lệ.\"}");
            return;
        }
        String message = json.has("message") ? json.get("message").getAsString() : "";
        if (message.isBlank()) {
            response.getWriter().print("{\"reply\":\"Bạn hãy nhập câu hỏi nhé.\"}");
            return;
        }
        if (message.length() > Constants.CHAT_MAX_MESSAGE_LENGTH) {
            message = message.substring(0, Constants.CHAT_MAX_MESSAGE_LENGTH);
        }

        // Giới hạn 20 tin nhắn/giờ/session
        if (isRateLimited(session)) {
            JsonObject out = new JsonObject();
            out.addProperty("reply", "Bạn đã hỏi khá nhiều trong giờ này. "
                    + "Hãy thử lại sau ít phút, hoặc tự tìm sân ở trang Tìm sân nhé.");
            response.getWriter().print(gson.toJson(out));
            return;
        }

        // Lịch sử hội thoại từ client gửi lên
        List<String[]> history = new ArrayList<>();
        if (json.has("history") && json.get("history").isJsonArray()) {
            for (JsonElement el : json.getAsJsonArray("history")) {
                JsonArray pair = el.getAsJsonArray();
                if (pair.size() == 2) {
                    history.add(new String[]{pair.get(0).getAsString(), pair.get(1).getAsString()});
                }
            }
        }

        try {
            ChatService.ChatResult result = chatService.chat(user, message, history);

            // Lưu đề xuất đặt sân vào session (nếu có) để chờ xác nhận
            if (result.proposal != null) {
                session.setAttribute(Constants.SESSION_CHAT_PROPOSAL, result.proposal);
            }

            JsonObject out = new JsonObject();
            out.addProperty("reply", result.reply);
            out.addProperty("mode", result.mode);
            JsonArray suggestions = new JsonArray();
            for (String s : ChatService.SUGGESTIONS) {
                suggestions.add(s);
            }
            out.add("suggestions", suggestions);

            JsonArray cards = new JsonArray();
            for (Field f : result.fieldCards) {
                JsonObject card = new JsonObject();
                card.addProperty("id", f.getId());
                card.addProperty("name", f.getName());
                card.addProperty("size", f.getSize());
                card.addProperty("district", f.getDistrict());
                card.addProperty("city", f.getCity());
                card.addProperty("imageUrl", f.getImageUrl() == null ? "" : f.getImageUrl());
                card.addProperty("priceNormal", f.getPriceNormal());
                card.addProperty("pricePeak", f.getPricePeak());
                card.addProperty("avgRating", f.getAvgRating());
                card.addProperty("reviewCount", f.getReviewCount());
                cards.add(card);
            }
            out.add("fieldCards", cards);

            if (result.proposal != null) {
                JsonObject proposal = new JsonObject();
                proposal.addProperty("token", result.proposal.token);
                proposal.addProperty("fieldId", result.proposal.fieldId);
                proposal.addProperty("fieldName", result.proposal.fieldName);
                proposal.addProperty("date", result.proposal.date);
                proposal.addProperty("startTime", result.proposal.startTime);
                proposal.addProperty("endTime", result.proposal.endTime);
                proposal.addProperty("totalPrice", result.proposal.totalPrice);
                out.add("proposal", proposal);
            } else {
                out.add("proposal", null);
            }
            response.getWriter().print(gson.toJson(out));
        } catch (Exception e) {
            // Đảm bảo chatbot không bao giờ trả HTTP 500 khi demo
            JsonObject fallbackOut = new JsonObject();
            fallbackOut.addProperty("reply", "Trợ lý Kèo Sân đang bận nhẹ, bạn thử hỏi lại hoặc tìm sân trực tiếp nhé.");
            fallbackOut.addProperty("mode", "FAQ");
            response.getWriter().print(gson.toJson(fallbackOut));
        }
    }

    /** Đếm số tin nhắn trong 1 giờ qua của session này. */
    @SuppressWarnings("unchecked")
    private boolean isRateLimited(HttpSession session) {
        long now = System.currentTimeMillis();
        List<Long> timestamps = (List<Long>) session.getAttribute("chatTimestamps");
        if (timestamps == null) {
            timestamps = new ArrayList<>();
        }
        timestamps.removeIf(t -> now - t > 3600_000L);
        if (timestamps.size() >= Constants.CHAT_MAX_PER_HOUR) {
            session.setAttribute("chatTimestamps", timestamps);
            return true;
        }
        timestamps.add(now);
        session.setAttribute("chatTimestamps", timestamps);
        return false;
    }
}
