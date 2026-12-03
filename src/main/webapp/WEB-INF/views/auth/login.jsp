<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-md mx-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl p-6">
    <h1 class="text-xl font-bold mb-4">Dang nhap</h1>
    <c:if test="${param.registered == '1'}">
        <p class="mb-3 text-emerald-600">Dang ky thanh cong. Hay dang nhap.</p>
    </c:if>
    <form action="${pageContext.request.contextPath}/login" method="post" class="space-y-4">
        <input type="hidden" name="returnUrl" value="<c:out value='${returnUrl}'/>">
        <div>
            <label>Email</label>
            <input type="email" name="email" required placeholder="admin@sanbong.vn">
        </div>
        <div>
            <label>Mat khau</label>
            <input type="password" name="password" required>
        </div>
        <button class="w-full bg-emerald-600 text-white rounded-xl py-2.5">Dang nhap</button>
    </form>
    <p class="text-sm mt-4 text-zinc-500">Chua co tai khoan? <a class="text-emerald-600" href="${pageContext.request.contextPath}/register">Dang ky</a></p>
    <div class="mt-5 text-xs text-zinc-500 dark:text-zinc-400 border-t border-zinc-200 dark:border-zinc-800 pt-3">
        Tai khoan demo: admin@sanbong.vn / Admin@123 · owner@sanbong.vn / Owner@123 · khach@sanbong.vn / Khach@123
    </div>
</div>

<jsp:include page="../layout/footer.jsp"/>
