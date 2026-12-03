<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-2xl font-bold mb-4">Kenh chu san</h1>
<div class="grid md:grid-cols-3 gap-4 mb-6">
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5"><p class="text-sm text-zinc-500">So san cua ban</p><p class="text-3xl font-bold mt-1">${fieldCount}</p></div>
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5"><p class="text-sm text-zinc-500">Tong lich dat</p><p class="text-3xl font-bold mt-1">${bookingCount}</p></div>
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5"><p class="text-sm text-zinc-500">Doanh thu uoc tinh</p><p class="text-3xl font-bold mt-1"><fmt:formatNumber value="${revenue}"/>d</p></div>
</div>
<div class="flex gap-3 mb-6">
    <a href="${pageContext.request.contextPath}/owner/fields" class="bg-emerald-600 text-white rounded-xl px-5 py-2">Quan ly san</a>
    <a href="${pageContext.request.contextPath}/owner/fields/form" class="border border-zinc-300 dark:border-zinc-700 rounded-xl px-5 py-2">Dang san moi</a>
    <a href="${pageContext.request.contextPath}/owner/bookings" class="border border-zinc-300 dark:border-zinc-700 rounded-xl px-5 py-2">Lich dat</a>
</div>
<h2 class="font-bold mb-3">Lich dat gan nhat</h2>
<c:choose>
    <c:when test="${empty lstBooking}"><p class="text-zinc-500">Chua co lich dat nao.</p></c:when>
    <c:otherwise>
        <div class="overflow-x-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl">
            <table><thead><tr><th>Ma</th><th>San</th><th>Khach</th><th>Ngay gio</th><th>Tien</th><th>Trang thai</th></tr></thead>
            <tbody><c:forEach var="b" items="${lstBooking}"><tr>
                <td>${b.bookingCode}</td><td><c:out value="${b.fieldName}"/></td><td><c:out value="${b.userName}"/></td>
                <td>${b.bookingDate} ${b.startTime.toString().substring(0,5)}-${b.endTime.toString().substring(0,5)}</td>
                <td><fmt:formatNumber value="${b.totalPrice}"/>d</td><td>${b.status}</td>
            </tr></c:forEach></tbody></table>
        </div>
    </c:otherwise>
</c:choose>

<jsp:include page="../layout/footer.jsp"/>
