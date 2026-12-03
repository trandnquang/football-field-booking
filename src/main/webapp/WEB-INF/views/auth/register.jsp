<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-md mx-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl p-6">
    <h1 class="text-xl font-bold mb-4">Dang ky tai khoan</h1>
    <form action="${pageContext.request.contextPath}/register" method="post" class="space-y-4">
        <div>
            <label>Ho ten</label>
            <input type="text" name="fullName" required>
        </div>
        <div>
            <label>Email</label>
            <input type="email" name="email" required>
        </div>
        <div>
            <label>So dien thoai</label>
            <input type="text" name="phone">
        </div>
        <div>
            <label>Mat khau (it nhat 6 ky tu)</label>
            <input type="password" name="password" required minlength="6">
        </div>
        <button class="w-full bg-emerald-600 text-white rounded-xl py-2.5">Dang ky</button>
    </form>
    <p class="text-sm mt-4 text-zinc-500">Da co tai khoan? <a class="text-emerald-600" href="${pageContext.request.contextPath}/login">Dang nhap</a></p>
    <p class="text-xs mt-3 text-zinc-500">Tai khoan moi la nguoi choi. Khi ban dang san dau tien, he thong se nang ban len chu san.</p>
</div>

<jsp:include page="../layout/footer.jsp"/>
