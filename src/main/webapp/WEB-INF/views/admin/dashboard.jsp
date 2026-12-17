<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="dashboard">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#22C55E]">Platform Command Center</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Quản trị Kèo Sân</h1>
</div>

<%-- KPI SCOREBOARD CARDS --%>
<div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4 mb-6 ks-num">
    <div class="ks-card p-5 border-l-4 border-l-[#16A34A] flex items-center justify-between gap-3">
        <div>
            <div class="text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)]">Tổng số sân</div>
            <div class="font-display text-4xl font-extrabold mt-1">${fieldCount}</div>
            <div class="text-xs text-[#F97316] font-semibold mt-0.5">${pendingCount} sân chờ duyệt</div>
        </div>
        <span class="w-11 h-11 rounded-xl bg-emerald-500/15 text-[#16A34A] flex items-center justify-center shrink-0">
            <i data-lucide="map-pinned" class="w-5 h-5"></i>
        </span>
    </div>

    <div class="ks-card p-5 border-l-4 border-l-[#0284C7] flex items-center justify-between gap-3">
        <div>
            <div class="text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)]">Người dùng</div>
            <div class="font-display text-4xl font-extrabold mt-1">${userCount}</div>
            <div class="text-xs text-[var(--ks-text-muted)] mt-0.5">Tổng tài khoản hệ thống</div>
        </div>
        <span class="w-11 h-11 rounded-xl bg-sky-500/15 text-[#0284C7] flex items-center justify-center shrink-0">
            <i data-lucide="users" class="w-5 h-5"></i>
        </span>
    </div>

    <div class="ks-card p-5 border-l-4 border-l-[#F97316] flex items-center justify-between gap-3">
        <div>
            <div class="text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)]">Tổng lịch đặt</div>
            <div class="font-display text-4xl font-extrabold mt-1">${bookingCount}</div>
            <div class="text-xs text-[var(--ks-text-muted)] mt-0.5">Trên toàn nền tảng</div>
        </div>
        <span class="w-11 h-11 rounded-xl bg-orange-500/15 text-[#F97316] flex items-center justify-center shrink-0">
            <i data-lucide="calendar-check" class="w-5 h-5"></i>
        </span>
    </div>

    <div class="ks-card p-5 border-l-4 border-l-[#22C55E] flex items-center justify-between gap-3">
        <div>
            <div class="text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)]">Doanh thu nền tảng</div>
            <div class="font-display text-3xl font-extrabold text-[#16A34A] mt-1">
                <fmt:formatNumber value="${revenue}" type="number"/>đ
            </div>
            <div class="text-xs text-[var(--ks-text-muted)] mt-0.5">Tổng giá trị đơn hợp lệ</div>
        </div>
        <span class="w-11 h-11 rounded-xl bg-emerald-500/15 text-[#16A34A] flex items-center justify-center shrink-0">
            <i data-lucide="wallet" class="w-5 h-5"></i>
        </span>
    </div>
</div>

<div class="grid gap-6 lg:grid-cols-[1.5fr_1fr] items-start">
    <%-- Quick Operational Modules --%>
    <div class="grid gap-4 sm:grid-cols-2">
        <a href="${ctx}/admin/fields" class="ks-card ks-card-hover p-5 space-y-2">
            <div class="flex items-center justify-between">
                <span class="w-10 h-10 rounded-lg bg-emerald-500/15 text-[#16A34A] flex items-center justify-center">
                    <i data-lucide="badge-check" class="w-5 h-5"></i>
                </span>
                <c:if test="${pendingCount > 0}">
                    <span class="ks-pill ks-pill-peak ks-num">${pendingCount} chờ duyệt</span>
                </c:if>
            </div>
            <h2 class="font-bold text-base">Duyệt &amp; Quản lý sân</h2>
            <p class="text-xs text-[var(--ks-text-muted)]">Duyệt hoặc từ chối sân mới đăng kèm lý do phản hồi chủ sân.</p>
        </a>

        <a href="${ctx}/admin/users" class="ks-card ks-card-hover p-5 space-y-2">
            <div class="flex items-center justify-between">
                <span class="w-10 h-10 rounded-lg bg-sky-500/15 text-[#0284C7] flex items-center justify-center">
                    <i data-lucide="users" class="w-5 h-5"></i>
                </span>
                <span class="text-xs font-bold text-[var(--ks-text-muted)] ks-num">${userCount} TK</span>
            </div>
            <h2 class="font-bold text-base">Người dùng</h2>
            <p class="text-xs text-[var(--ks-text-muted)]">Tìm kiếm theo vai trò, khóa/mở khóa tài khoản vi phạm.</p>
        </a>

        <a href="${ctx}/admin/bookings" class="ks-card ks-card-hover p-5 space-y-2">
            <div class="flex items-center justify-between">
                <span class="w-10 h-10 rounded-lg bg-orange-500/15 text-[#F97316] flex items-center justify-center">
                    <i data-lucide="calendar-days" class="w-5 h-5"></i>
                </span>
                <span class="text-xs font-bold text-[var(--ks-text-muted)] ks-num">${bookingCount} đơn</span>
            </div>
            <h2 class="font-bold text-base">Toàn bộ lịch đặt</h2>
            <p class="text-xs text-[var(--ks-text-muted)]">Theo dõi trạng thái thanh toán và lịch sử đặt toàn hệ thống.</p>
        </a>

        <a href="${ctx}/admin/reviews" class="ks-card ks-card-hover p-5 space-y-2">
            <span class="w-10 h-10 rounded-lg bg-emerald-500/15 text-[#16A34A] flex items-center justify-center">
                <i data-lucide="message-square-heart" class="w-5 h-5"></i>
            </span>
            <h2 class="font-bold text-base">Kiểm duyệt đánh giá</h2>
            <p class="text-xs text-[var(--ks-text-muted)]">Ẩn đánh giá không phù hợp, hiện lại khi cần thiết.</p>
        </a>

        <a href="${ctx}/admin/chat-logs" class="ks-card ks-card-hover p-5 space-y-2 sm:col-span-2">
            <span class="w-10 h-10 rounded-lg bg-[#0B1220] text-[#22C55E] flex items-center justify-center">
                <i data-lucide="bot" class="w-5 h-5"></i>
            </span>
            <h2 class="font-bold text-base">Nhật ký Chatbot AI &amp; Hộp thư gửi đi</h2>
            <p class="text-xs text-[var(--ks-text-muted)]">Kiểm tra lịch sử hỏi đáp Gemini / FAQ và email đặt lại mật khẩu mô phỏng.</p>
        </a>
    </div>

    <%-- Real-data Chart: Trạng thái duyệt sân --%>
    <div class="ks-card p-5">
        <h2 class="font-display text-xl font-extrabold uppercase tracking-wide mb-3">Tình trạng duyệt sân</h2>
        <div class="h-52 flex items-center justify-center">
            <canvas id="adminFieldChart"></canvas>
        </div>
        <p class="text-xs text-center text-[var(--ks-text-muted)] mt-3 ks-num">
            Tổng ${fieldCount} sân (${pendingCount} chờ duyệt · ${fieldCount - pendingCount} đã duyệt/từ chối).
        </p>
    </div>
</div>

<script>
    (function () {
        var pending = ${pendingCount};
        var processed = Math.max(0, ${fieldCount} - pending);

        function drawAdminChart() {
            if (!window.Chart) return;
            var dark = document.documentElement.getAttribute('data-theme') === 'keosan-dark';
            var textColor = dark ? '#CBD5E1' : '#334155';
            var el = document.getElementById('adminFieldChart');
            if (!el) return;
            if (el._chart) el._chart.destroy();
            el._chart = new Chart(el, {
                type: 'doughnut',
                data: {
                    labels: ['Đã xử lý (Duyệt/Từ chối)', 'Đang chờ duyệt'],
                    datasets: [{
                        data: [processed, pending],
                        backgroundColor: ['#16A34A', '#F97316'],
                        borderWidth: 0
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    cutout: '68%',
                    plugins: { legend: { position: 'bottom', labels: { color: textColor } } }
                }
            });
        }

        document.addEventListener('DOMContentLoaded', drawAdminChart);
        window.addEventListener('keosan-theme-change', drawAdminChart);
    })();
</script>

</t:dashboard-layout>
