<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Player Profile</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Hồ sơ cá nhân</h1>
</div>

<div class="grid gap-6 lg:grid-cols-2 items-start max-w-4xl">
    <form method="post" action="${ctx}/profile" class="ks-card p-6 space-y-4">
        <h2 class="font-display text-2xl font-extrabold uppercase flex items-center gap-2 pb-3 border-b border-[var(--ks-border)]">
            <i data-lucide="user-round" class="w-5 h-5 text-[#16A34A]"></i> Thông tin tài khoản
        </h2>
        <div>
            <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Email (không đổi được)</label>
            <input type="email" value="<c:out value='${sessionScope.currentUser.email}'/>" disabled class="ks-input w-full">
        </div>
        <div>
            <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Họ tên</label>
            <input type="text" name="fullName" value="<c:out value='${sessionScope.currentUser.fullName}'/>" required class="ks-input w-full">
        </div>
        <div>
            <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Số điện thoại</label>
            <input type="tel" name="phone" value="<c:out value='${sessionScope.currentUser.phone}'/>" class="ks-input w-full ks-num">
        </div>
        <div class="flex items-center gap-2 text-sm pt-1">
            <span class="text-[var(--ks-text-muted)]">Vai trò:</span>
            <c:choose>
                <c:when test="${sessionScope.currentUser.role == 'ADMIN'}"><span class="ks-pill ks-pill-danger">Quản trị viên</span></c:when>
                <c:when test="${sessionScope.currentUser.role == 'OWNER'}"><span class="ks-pill ks-pill-success">Chủ sân</span></c:when>
                <c:otherwise><span class="ks-pill ks-pill-neutral">Người chơi</span></c:otherwise>
            </c:choose>
        </div>
        <button type="submit" class="ks-btn ks-btn-primary">Lưu thay đổi</button>
    </form>

    <form method="post" action="${ctx}/profile" class="ks-card p-6 space-y-4">
        <h2 class="font-display text-2xl font-extrabold uppercase flex items-center gap-2 pb-3 border-b border-[var(--ks-border)]">
            <i data-lucide="key-round" class="w-5 h-5 text-[#F97316]"></i> Đổi mật khẩu
        </h2>
        <input type="hidden" name="action" value="changePassword">
        <div>
            <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Mật khẩu hiện tại</label>
            <input type="password" name="currentPassword" required class="ks-input w-full" placeholder="••••••••">
        </div>
        <div>
            <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Mật khẩu mới (ít nhất 6 ký tự)</label>
            <input type="password" name="newPassword" required minlength="6" class="ks-input w-full" placeholder="••••••••">
        </div>
        <button type="submit" class="ks-btn ks-btn-outline">Cập nhật mật khẩu</button>
    </form>
</div>

<jsp:include page="../layout/footer.jsp"/>
