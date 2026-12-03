<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-2xl font-bold mb-4">Lich dat san cua toi</h1>
<c:choose>
    <c:when test="${empty lstBooking}"><p class="text-zinc-500">Chua co lich dat nao cho san cua ban.</p></c:when>
    <c:otherwise>
        <div class="overflow-x-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl">
            <table><thead><tr><th>Ma</th><th>San</th><th>Khach</th><th>Ngay gio</th><th>Tien</th><th>Trang thai</th><th></th></tr></thead>
            <tbody><c:forEach var="b" items="${lstBooking}"><tr>
                <td>${b.bookingCode}</td><td><c:out value="${b.fieldName}"/></td><td><c:out value="${b.userName}"/></td>
                <td>${b.bookingDate} ${b.startTime.toString().substring(0,5)}-${b.endTime.toString().substring(0,5)}</td>
                <td><fmt:formatNumber value="${b.totalPrice}"/>d</td><td>${b.status}</td>
                <td class="whitespace-nowrap">
                    <c:if test="${b.status == 'CONFIRMED'}">
                        <form action="${pageContext.request.contextPath}/owner/bookings" method="post" class="inline mr-3">
                            <input type="hidden" name="bookingId" value="${b.id}">
                            <button class="text-emerald-600">Hoan thanh</button>
                        </form>
                    </c:if>
                    <c:if test="${b.status == 'PENDING' or b.status == 'CONFIRMED'}">
                        <form action="${pageContext.request.contextPath}/booking/cancel" method="post" class="inline" onsubmit="return confirm('Huy lich nay?')">
                            <input type="hidden" name="bookingId" value="${b.id}">
                            <input type="hidden" name="back" value="/owner/bookings">
                            <button class="text-red-600">Huy</button>
                        </form>
                    </c:if>
                </td>
            </tr></c:forEach></tbody></table>
        </div>
    </c:otherwise>
</c:choose>

<jsp:include page="../layout/footer.jsp"/>
