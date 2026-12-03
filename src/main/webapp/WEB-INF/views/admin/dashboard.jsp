<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-2xl font-bold mb-4">Quan tri nen tang</h1>
<div class="grid md:grid-cols-5 gap-4 mb-6">
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5"><p class="text-sm text-zinc-500">Tong so san</p><p class="text-3xl font-bold mt-1">${fieldCount}</p></div>
    <div class="border border-amber-300 dark:border-amber-800 rounded-2xl p-5"><p class="text-sm text-zinc-500">San cho duyet</p><p class="text-3xl font-bold mt-1">${pendingCount}</p></div>
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5"><p class="text-sm text-zinc-500">Nguoi dung</p><p class="text-3xl font-bold mt-1">${userCount}</p></div>
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5"><p class="text-sm text-zinc-500">Lich dat</p><p class="text-3xl font-bold mt-1">${bookingCount}</p></div>
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5"><p class="text-sm text-zinc-500">Doanh thu ghi so</p><p class="text-2xl font-bold mt-1"><fmt:formatNumber value="${revenue}"/>d</p></div>
</div>
<div class="flex gap-3 flex-wrap">
    <a href="${pageContext.request.contextPath}/admin/fields" class="bg-emerald-600 text-white rounded-xl px-5 py-2">Duyet san (${pendingCount})</a>
    <a href="${pageContext.request.contextPath}/admin/users" class="border border-zinc-300 dark:border-zinc-700 rounded-xl px-5 py-2">Nguoi dung</a>
    <a href="${pageContext.request.contextPath}/admin/bookings" class="border border-zinc-300 dark:border-zinc-700 rounded-xl px-5 py-2">Toan bo lich dat</a>
</div>
<p class="text-sm text-zinc-500 mt-6">Admin la ben trung gian van hanh nen tang: duyet san moi, khoa tai khoan vi pham, theo doi lich dat. Chu san tu quan ly san va gia cua minh.</p>

<jsp:include page="../layout/footer.jsp"/>
