<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="../layout/header.jsp"/>
<div class="ks-card max-w-lg mx-auto p-10 text-center space-y-4 my-8">
    <div class="w-16 h-16 mx-auto rounded-2xl bg-red-500/15 border border-red-500/35 text-[#DC2626] flex items-center justify-center">
        <i data-lucide="server-crash" class="w-8 h-8"></i>
    </div>
    <h1 class="font-display text-4xl font-extrabold uppercase">500 — Lỗi máy chủ</h1>
    <p class="text-sm text-[var(--ks-text-muted)]">Hệ thống gặp trục trặc. Vui lòng thử lại sau ít phút.</p>
    <a href="${pageContext.request.contextPath}/home" class="ks-btn ks-btn-primary">Về trang chủ</a>
</div>
<jsp:include page="../layout/footer.jsp"/>
