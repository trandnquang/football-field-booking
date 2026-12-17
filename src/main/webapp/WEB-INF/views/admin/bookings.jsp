<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="bookings">

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Platform Ledger</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Toàn bộ lịch đặt</h1>
</div>

<div class="ks-card overflow-hidden">
    <div class="ks-table-wrap">
        <table class="ks-table ks-num">
            <thead><tr><th>Mã lịch</th><th>Khách</th><th>Sân</th><th>Ngày / giờ</th><th>Tổng tiền</th><th>Trạng thái</th></tr></thead>
            <tbody>
                <c:forEach var="b" items="${lstBooking}">
                    <tr>
                        <td class="font-mono font-bold">${b.bookingCode}</td>
                        <td class="font-semibold"><c:out value="${b.userName}"/></td>
                        <td><c:out value="${b.fieldName}"/></td>
                        <td class="whitespace-nowrap">
                            <fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy"/> · ${b.startTime.toString().substring(0,5)}–${b.endTime.toString().substring(0,5)}
                        </td>
                        <td class="font-bold text-[#16A34A]"><fmt:formatNumber value="${b.totalPrice}" type="number"/>đ</td>
                        <td>
                            <c:choose>
                                <c:when test="${b.status == 'PENDING'}"><span class="ks-pill ks-pill-warning">Chờ thanh toán</span></c:when>
                                <c:when test="${b.status == 'CONFIRMED'}"><span class="ks-pill ks-pill-success">Đã xác nhận</span></c:when>
                                <c:when test="${b.status == 'COMPLETED'}"><span class="ks-pill ks-pill-info">Đã đá xong</span></c:when>
                                <c:when test="${b.status == 'CANCELLED'}"><span class="ks-pill ks-pill-danger">Đã hủy</span></c:when>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
    <c:if test="${empty lstBooking}">
        <div class="p-10 text-center text-[var(--ks-text-muted)]">Chưa có lịch đặt nào.</div>
    </c:if>
</div>

</t:dashboard-layout>
