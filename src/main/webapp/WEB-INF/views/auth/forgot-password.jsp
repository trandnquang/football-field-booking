<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="max-w-md mx-auto py-4">
    <div class="ks-card overflow-hidden">
        <div class="px-6 py-5 bg-[#0B1220] text-white text-center">
            <h1 class="font-display text-3xl font-extrabold uppercase">Quên mật khẩu</h1>
            <p class="text-xs text-slate-300 mt-1">Nhập email đã đăng ký, Kèo Sân sẽ tạo link đặt lại mật khẩu (hiệu lực 30 phút).</p>
        </div>
        <form method="post" action="${ctx}/forgot-password" class="p-6 space-y-4">
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Email</label>
                <input type="email" name="email" required class="ks-input w-full" placeholder="ban@example.com">
            </div>
            <button type="submit" class="ks-btn ks-btn-primary ks-btn-lg w-full justify-center">Gửi link đặt lại mật khẩu</button>
            <a href="${ctx}/login" class="block text-center text-sm font-semibold text-[var(--ks-text-muted)] hover:text-[#16A34A]">Quay lại đăng nhập</a>
        </form>
    </div>
</div>

<jsp:include page="../layout/footer.jsp"/>
