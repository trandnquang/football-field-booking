<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="bookings">

<h1 class="text-3xl font-extrabold mb-6">Toàn bộ lịch đặt</h1>

<div class="card bg-base-100 shadow-sm overflow-x-auto">
    <table class="table">
        <thead><tr><th>Mã lịch</th><th>Khách</th><th>Sân</th><th>Ngày / giờ</th><th>Tổng tiền</th><th>Trạng thái</th></tr></thead>
        <tbody>
            <c:forEach var="b" items="${lstBooking}">
                <tr>
                    <td class="font-mono font-semibold">${b.bookingCode}</td>
                    <td><c:out value="${b.userName}"/></td>
                    <td><c:out value="${b.fieldName}"/></td>
                    <td><fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy"/> · ${b.startTime.toString().substring(0,5)}–${b.endTime.toString().substring(0,5)}</td>
                    <td><fmt:formatNumber value="${b.totalPrice}" type="number"/>đ</td>
                    <td>
                        <c:choose>
                            <c:when test="${b.status == 'PENDING'}"><span class="badge badge-warning">Chờ thanh toán</span></c:when>
                            <c:when test="${b.status == 'CONFIRMED'}"><span class="badge badge-success">Đã xác nhận</span></c:when>
                            <c:when test="${b.status == 'COMPLETED'}"><span class="badge badge-info">Đã đá xong</span></c:when>
                            <c:when test="${b.status == 'CANCELLED'}"><span class="badge badge-error">Đã hủy</span></c:when>
                        </c:choose>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
    <c:if test="${empty lstBooking}">
        <div class="p-8 text-center opacity-70">Chưa có lịch đặt nào.</div>
    </c:if>
</div>

</t:dashboard-layout>
