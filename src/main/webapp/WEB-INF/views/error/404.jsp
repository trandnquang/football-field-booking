<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<jsp:include page="../layout/header.jsp"/>
<div class="card bg-base-100 shadow-sm max-w-lg mx-auto">
    <div class="card-body items-center text-center py-12 gap-3">
        <i data-lucide="search-x" class="w-16 h-16 opacity-40"></i>
        <h1 class="text-3xl font-extrabold">404 — Không tìm thấy trang</h1>
        <p class="opacity-70">Trang bạn tìm không tồn tại hoặc đã được chuyển đi.</p>
        <a href="${pageContext.request.contextPath}/home" class="btn btn-primary">Về trang chủ</a>
    </div>
</div>
<jsp:include page="../layout/footer.jsp"/>
