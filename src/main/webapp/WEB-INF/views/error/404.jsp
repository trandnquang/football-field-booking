<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="../layout/header.jsp"/>
<div class="ks-card max-w-lg mx-auto p-10 text-center space-y-4 my-8">
    <div class="w-16 h-16 mx-auto rounded-2xl bg-orange-500/15 border border-orange-500/35 text-[#F97316] flex items-center justify-center">
        <i data-lucide="search-x" class="w-8 h-8"></i>
    </div>
    <h1 class="font-display text-4xl font-extrabold uppercase">404 — Không tìm thấy trang</h1>
    <p class="text-sm text-[var(--ks-text-muted)]">Trang bạn tìm không tồn tại hoặc đã được chuyển đi.</p>
    <a href="${pageContext.request.contextPath}/home" class="ks-btn ks-btn-primary">Về trang chủ</a>
</div>
<jsp:include page="../layout/footer.jsp"/>
