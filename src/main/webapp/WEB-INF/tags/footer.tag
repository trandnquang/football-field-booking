<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%-- Custom Tag: Footer dùng chung của Kèo Sân + chatbot widget + script cuối trang --%>
<footer class="footer sm:grid-flow-col bg-base-100 text-base-content p-10 mt-10 border-t border-base-300">
    <aside>
        <div class="flex items-center gap-2 text-xl font-extrabold">
            <span class="bg-primary text-primary-content rounded-lg p-1.5 inline-flex">
                <i data-lucide="volleyball" class="w-5 h-5"></i>
            </span>
            Kèo&nbsp;<span class="text-primary">Sân</span>
        </div>
        <p class="max-w-xs text-sm opacity-70">
            Nền tảng đặt sân bóng đá 5/7/11 người. Chủ sân tự đăng sân,
            người chơi tự đặt, Kèo Sân vận hành nền tảng ở giữa.
        </p>
    </aside>
    <nav>
        <h6 class="footer-title">Người chơi</h6>
        <a class="link link-hover" href="${pageContext.request.contextPath}/fields">Tìm sân trống</a>
        <a class="link link-hover" href="${pageContext.request.contextPath}/my-bookings">Lịch của tôi</a>
        <a class="link link-hover" href="${pageContext.request.contextPath}/register">Tạo tài khoản</a>
    </nav>
    <nav>
        <h6 class="footer-title">Chủ sân</h6>
        <a class="link link-hover" href="${pageContext.request.contextPath}/owner/fields/form">Đăng sân cho thuê</a>
        <a class="link link-hover" href="${pageContext.request.contextPath}/owner/dashboard">Kênh chủ sân</a>
    </nav>
    <nav>
        <h6 class="footer-title">Chính sách</h6>
        <span class="text-sm opacity-70">Hủy trước 12h: hoàn 100%</span>
        <span class="text-sm opacity-70">Hủy trước 6–12h: hoàn 50%</span>
        <span class="text-sm opacity-70">Giờ vàng 17:00–21:00</span>
    </nav>
</footer>

<%-- Widget chatbot AI (Alpine.js) hiện ở mọi trang --%>
<jsp:include page="/WEB-INF/views/layout/chat-widget.jsp"/>

<script src="https://unpkg.com/lucide@latest"></script>
<script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>lucide.createIcons();</script>
</body>
</html>
