<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%-- Custom Tag: Footer dùng chung của Kèo Sân + chatbot widget + script cuối trang --%>
<footer class="bg-[#0B1220] text-slate-300 border-t-2 border-[#16A34A]/60 mt-14">
    <div class="mx-auto max-w-7xl px-4 lg:px-8 py-12 grid gap-8 sm:grid-cols-2 lg:grid-cols-4">
        <div class="space-y-3">
            <a href="${pageContext.request.contextPath}/home" class="inline-flex items-center gap-2.5">
                <span class="w-9 h-9 rounded-lg bg-gradient-to-br from-[#16A34A] to-[#064E3B] border border-emerald-400/40 flex items-center justify-center text-white">
                    <i data-lucide="shield" class="w-5 h-5"></i>
                </span>
                <span class="font-display text-2xl font-extrabold tracking-wide uppercase text-white">
                    Kèo <span class="text-[#22C55E]">Sân</span>
                </span>
            </a>
            <p class="text-sm text-slate-400 leading-relaxed">
                Nền tảng đặt và vận hành sân bóng đá phủi 5 / 7 / 11 người. Lịch trống cập nhật trực tiếp từng khung 30 phút, giá giờ vàng minh bạch, chống trùng lịch tuyệt đối.
            </p>
        </div>

        <div>
            <h6 class="font-display text-sm font-bold uppercase tracking-wider text-white mb-3">Người chơi</h6>
            <ul class="space-y-2 text-sm">
                <li><a class="hover:text-[#22C55E] transition-colors" href="${pageContext.request.contextPath}/fields">Tìm sân trống</a></li>
                <li><a class="hover:text-[#22C55E] transition-colors" href="${pageContext.request.contextPath}/fields?sort=rating">Sân đánh giá cao</a></li>
                <li><a class="hover:text-[#22C55E] transition-colors" href="${pageContext.request.contextPath}/my-bookings">Lịch đặt của tôi</a></li>
                <li><a class="hover:text-[#22C55E] transition-colors" href="${pageContext.request.contextPath}/register">Tạo tài khoản</a></li>
            </ul>
        </div>

        <div>
            <h6 class="font-display text-sm font-bold uppercase tracking-wider text-white mb-3">Chủ sân & Đối tác</h6>
            <ul class="space-y-2 text-sm">
                <li><a class="hover:text-[#22C55E] transition-colors" href="${pageContext.request.contextPath}/owner/fields/form">Đăng sân cho thuê</a></li>
                <li><a class="hover:text-[#22C55E] transition-colors" href="${pageContext.request.contextPath}/owner/dashboard">Kênh chủ sân</a></li>
                <li><a class="hover:text-[#22C55E] transition-colors" href="${pageContext.request.contextPath}/owner/bookings">Quản lý lịch & khóa sân</a></li>
            </ul>
        </div>

        <div>
            <h6 class="font-display text-sm font-bold uppercase tracking-wider text-white mb-3">Quy định vận hành</h6>
            <ul class="space-y-2 text-sm text-slate-400 ks-num">
                <li class="flex items-center gap-2">
                    <span class="w-1.5 h-1.5 rounded-full bg-[#22C55E]"></span>
                    Giờ mở cửa: <strong class="text-slate-200">05:00 – 23:00</strong>
                </li>
                <li class="flex items-center gap-2">
                    <span class="w-1.5 h-1.5 rounded-full bg-[#F97316]"></span>
                    Giờ vàng: <strong class="text-orange-400">17:00 – 21:00</strong>
                </li>
                <li class="flex items-center gap-2">
                    <span class="w-1.5 h-1.5 rounded-full bg-[#22C55E]"></span>
                    Hủy trước &ge;12h: hoàn <strong class="text-slate-200">100%</strong>
                </li>
                <li class="flex items-center gap-2">
                    <span class="w-1.5 h-1.5 rounded-full bg-[#EAB308]"></span>
                    Hủy 6–12h: hoàn <strong class="text-slate-200">50%</strong> · Đổi lịch &gt; 6h
                </li>
            </ul>
        </div>
    </div>
    <div class="border-t border-white/10 bg-[#070C16]">
        <div class="mx-auto max-w-7xl px-4 lg:px-8 py-4 flex flex-wrap items-center justify-between gap-2 text-xs text-slate-500">
            <span>&copy; 2026 Kèo Sân · Stadium Matchday &amp; Tactical Operations</span>
            <span>Java 17 · Jakarta Servlet 6.0 · JDBC Transaction</span>
        </div>
    </div>
</footer>

<%-- Widget chatbot AI (Alpine.js) hiện ở mọi trang --%>
<jsp:include page="/WEB-INF/views/layout/chat-widget.jsp"/>

<script src="https://cdn.jsdelivr.net/npm/lucide@1.94.0/dist/umd/lucide.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/flowbite@5.0.0/dist/flowbite.min.js"></script>
<script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.17.6/dist/cdn.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    if (window.lucide) { lucide.createIcons(); }
</script>
</body>
</html>
