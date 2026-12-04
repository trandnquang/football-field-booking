<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-3xl font-extrabold mb-6">Hồ sơ cá nhân</h1>

<div class="grid gap-6 lg:grid-cols-2 items-start max-w-4xl">
    <form method="post" action="${pageContext.request.contextPath}/profile" class="card bg-base-100 shadow-sm">
        <div class="card-body gap-4">
            <h2 class="font-bold text-lg flex items-center gap-2"><i data-lucide="user-round" class="w-5 h-5"></i> Thông tin tài khoản</h2>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Email (không đổi được)</span></label>
                <input type="email" value="${sessionScope.currentUser.email}" disabled class="input input-bordered w-full">
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Họ tên</span></label>
                <input type="text" name="fullName" value="${sessionScope.currentUser.fullName}" required class="input input-bordered w-full">
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Số điện thoại</span></label>
                <input type="tel" name="phone" value="${sessionScope.currentUser.phone}" class="input input-bordered w-full">
            </div>
            <div class="flex items-center gap-2 text-sm">
                <span class="opacity-70">Vai trò:</span>
                <c:choose>
                    <c:when test="${sessionScope.currentUser.role == 'ADMIN'}"><span class="badge badge-error">Quản trị viên</span></c:when>
                    <c:when test="${sessionScope.currentUser.role == 'OWNER'}"><span class="badge badge-primary">Chủ sân</span></c:when>
                    <c:otherwise><span class="badge badge-ghost">Người chơi</span></c:otherwise>
                </c:choose>
            </div>
            <button type="submit" class="btn btn-primary">Lưu thay đổi</button>
        </div>
    </form>

    <form method="post" action="${pageContext.request.contextPath}/profile" class="card bg-base-100 shadow-sm">
        <div class="card-body gap-4">
            <h2 class="font-bold text-lg flex items-center gap-2"><i data-lucide="key-round" class="w-5 h-5"></i> Đổi mật khẩu</h2>
            <input type="hidden" name="action" value="changePassword">
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Mật khẩu hiện tại</span></label>
                <input type="password" name="currentPassword" required class="input input-bordered w-full" placeholder="••••••••">
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Mật khẩu mới (ít nhất 6 ký tự)</span></label>
                <input type="password" name="newPassword" required minlength="6" class="input input-bordered w-full" placeholder="••••••••">
            </div>
            <button type="submit" class="btn btn-outline btn-primary">Đổi mật khẩu</button>
        </div>
    </form>
</div>

<jsp:include page="../layout/footer.jsp"/>
