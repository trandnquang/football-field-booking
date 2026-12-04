<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="../layout/header.jsp"/>
<div class="card bg-base-100 shadow-sm max-w-lg mx-auto">
    <div class="card-body items-center text-center py-12 gap-3">
        <i data-lucide="server-crash" class="w-16 h-16 opacity-40"></i>
        <h1 class="text-3xl font-extrabold">500 — Lỗi máy chủ</h1>
        <p class="opacity-70">Hệ thống gặp trục trặc. Vui lòng thử lại sau ít phút.</p>
        <a href="${pageContext.request.contextPath}/home" class="btn btn-primary">Về trang chủ</a>
    </div>
</div>
<jsp:include page="../layout/footer.jsp"/>
