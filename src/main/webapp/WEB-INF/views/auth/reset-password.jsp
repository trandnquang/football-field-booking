<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="max-w-md mx-auto py-4">
    <div class="ks-card overflow-hidden">
        <div class="px-6 py-5 bg-[#0B1220] text-white text-center">
            <h1 class="font-display text-3xl font-extrabold uppercase">Đặt lại mật khẩu</h1>
        </div>
        <form method="post" action="${ctx}/reset-password" class="p-6 space-y-4">
            <input type="hidden" name="token" value="${token}">
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Mật khẩu mới (ít nhất 6 ký tự)</label>
                <input type="password" name="newPassword" required minlength="6" class="ks-input w-full" placeholder="••••••••">
            </div>
            <button type="submit" class="ks-btn ks-btn-primary ks-btn-lg w-full justify-center">Đặt lại mật khẩu</button>
            <a href="${ctx}/login" class="block text-center text-sm font-semibold text-[var(--ks-text-muted)] hover:text-[#16A34A]">Quay lại đăng nhập</a>
        </form>
    </div>
</div>

<jsp:include page="../layout/footer.jsp"/>
