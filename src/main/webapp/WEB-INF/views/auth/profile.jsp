<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-md mx-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl p-6">
    <h1 class="text-xl font-bold mb-4">Ho so cua toi</h1>
    <form action="${pageContext.request.contextPath}/profile" method="post" class="space-y-4">
        <div>
            <label>Email (khong sua duoc)</label>
            <input type="email" value="${sessionScope.currentUser.email}" disabled>
        </div>
        <div>
            <label>Ho ten</label>
            <input type="text" name="fullName" value="<c:out value='${sessionScope.currentUser.fullName}'/>" required>
        </div>
        <div>
            <label>So dien thoai</label>
            <input type="text" name="phone" value="<c:out value='${sessionScope.currentUser.phone}'/>">
        </div>
        <div>
            <label>Vai tro</label>
            <input type="text" value="${sessionScope.currentUser.role}" disabled>
        </div>
        <button class="w-full bg-emerald-600 text-white rounded-xl py-2.5">Luu thay doi</button>
    </form>
</div>

<jsp:include page="../layout/footer.jsp"/>
