<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-2xl font-bold mb-4">Lich dat cua toi</h1>
<c:choose>
    <c:when test="${empty lstBooking}">
        <p class="text-zinc-500">Ban chua dat san nao. <a class="text-emerald-600" href="${pageContext.request.contextPath}/fields">Tim san ngay</a></p>
    </c:when>
    <c:otherwise>
        <div class="overflow-x-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl">
            <table>
                <thead><tr><th>Ma dat</th><th>San</th><th>Ngay</th><th>Gio</th><th>Tong tien</th><th>Trang thai</th><th></th></tr></thead>
                <tbody>
                <c:forEach var="b" items="${lstBooking}">
                    <tr>
                        <td><strong>${b.bookingCode}</strong></td>
                        <td><c:out value="${b.fieldName}"/></td>
                        <td>${b.bookingDate}</td>
                        <td>${b.startTime.toString().substring(0,5)} - ${b.endTime.toString().substring(0,5)}</td>
                        <td><fmt:formatNumber value="${b.totalPrice}"/>d</td>
                        <td>
                            <c:choose>
                                <c:when test="${b.status == 'PENDING'}"><span class="badge bg-amber-100 text-amber-800">Cho thanh toan</span></c:when>
                                <c:when test="${b.status == 'CONFIRMED'}"><span class="badge bg-emerald-100 text-emerald-800">Da xac nhan</span></c:when>
                                <c:when test="${b.status == 'COMPLETED'}"><span class="badge bg-zinc-200 text-zinc-700">Da da xong</span></c:when>
                                <c:otherwise><span class="badge bg-red-100 text-red-800">Da huy</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="whitespace-nowrap">
                            <c:if test="${b.status == 'PENDING'}">
                                <a class="text-emerald-600 mr-3" href="${pageContext.request.contextPath}/payment?bookingId=${b.id}">Thanh toan</a>
                            </c:if>
                            <c:if test="${b.status == 'PENDING' or b.status == 'CONFIRMED'}">
                                <form action="${pageContext.request.contextPath}/booking/cancel" method="post" class="inline" onsubmit="return confirm('Huy lich nay?')">
                                    <input type="hidden" name="bookingId" value="${b.id}">
                                    <input type="hidden" name="back" value="/my-bookings">
                                    <button class="text-red-600">Huy</button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </c:otherwise>
</c:choose>

<jsp:include page="../layout/footer.jsp"/>
