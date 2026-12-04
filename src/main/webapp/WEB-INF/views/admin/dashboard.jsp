<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="dashboard">

<h1 class="text-3xl font-extrabold mb-6">Quản trị Kèo Sân</h1>

<div class="stats stats-vertical sm:stats-horizontal shadow-sm bg-base-100 w-full mb-6">
    <div class="stat">
        <div class="stat-figure text-primary"><i data-lucide="volleyball" class="w-8 h-8"></i></div>
        <div class="stat-title">Tổng số sân</div>
        <div class="stat-value">${fieldCount}</div>
        <div class="stat-desc">${pendingCount} sân chờ duyệt</div>
    </div>
    <div class="stat">
        <div class="stat-figure text-secondary"><i data-lucide="users" class="w-8 h-8"></i></div>
        <div class="stat-title">Người dùng</div>
        <div class="stat-value">${userCount}</div>
    </div>
    <div class="stat">
        <div class="stat-figure text-accent"><i data-lucide="calendar-check" class="w-8 h-8"></i></div>
        <div class="stat-title">Lịch đặt</div>
        <div class="stat-value">${bookingCount}</div>
    </div>
    <div class="stat">
        <div class="stat-figure text-success"><i data-lucide="wallet" class="w-8 h-8"></i></div>
        <div class="stat-title">Doanh thu nền tảng</div>
        <div class="stat-value text-2xl"><fmt:formatNumber value="${revenue}" type="number"/>đ</div>
    </div>
</div>

<div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
    <a href="${pageContext.request.contextPath}/admin/fields" class="card bg-base-100 shadow-sm hover:shadow-lg transition-shadow">
        <div class="card-body">
            <h2 class="card-title"><i data-lucide="badge-check" class="w-6 h-6 text-primary"></i> Duyệt sân</h2>
            <p class="opacity-70 text-sm">Duyệt hoặc từ chối sân mới đăng. Hiện có <b>${pendingCount}</b> sân chờ duyệt.</p>
        </div>
    </a>
    <a href="${pageContext.request.contextPath}/admin/users" class="card bg-base-100 shadow-sm hover:shadow-lg transition-shadow">
        <div class="card-body">
            <h2 class="card-title"><i data-lucide="users" class="w-6 h-6 text-primary"></i> Người dùng</h2>
            <p class="opacity-70 text-sm">Xem danh sách tài khoản, khóa/mở khóa khi vi phạm.</p>
        </div>
    </a>
    <a href="${pageContext.request.contextPath}/admin/bookings" class="card bg-base-100 shadow-sm hover:shadow-lg transition-shadow">
        <div class="card-body">
            <h2 class="card-title"><i data-lucide="calendar-days" class="w-6 h-6 text-primary"></i> Lịch đặt</h2>
            <p class="opacity-70 text-sm">Toàn bộ lịch đặt trên nền tảng.</p>
        </div>
    </a>
    <a href="${pageContext.request.contextPath}/admin/reviews" class="card bg-base-100 shadow-sm hover:shadow-lg transition-shadow">
        <div class="card-body">
            <h2 class="card-title"><i data-lucide="message-square-heart" class="w-6 h-6 text-primary"></i> Kiểm duyệt đánh giá</h2>
            <p class="opacity-70 text-sm">Ẩn đánh giá vi phạm, hiện lại khi cần.</p>
        </div>
    </a>
    <a href="${pageContext.request.contextPath}/admin/chat-logs" class="card bg-base-100 shadow-sm hover:shadow-lg transition-shadow">
        <div class="card-body">
            <h2 class="card-title"><i data-lucide="bot" class="w-6 h-6 text-primary"></i> Nhật ký chatbot</h2>
            <p class="opacity-70 text-sm">Xem người dùng hỏi gì, chatbot trả lời ra sao; kèm hộp thư gửi đi mô phỏng.</p>
        </div>
    </a>
</div>

</t:dashboard-layout>
