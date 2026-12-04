<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="bookings">

<div class="flex flex-wrap items-center justify-between gap-3 mb-6">
    <div>
        <h1 class="text-3xl font-extrabold">Lịch đặt tại sân của tôi</h1>
        <p class="opacity-70 text-sm">Quản lý đơn đặt, xác nhận thu tiền mặt và khóa nhanh khung giờ bảo trì / khách đặt trực tiếp.</p>
    </div>
    <button type="button" class="btn btn-accent text-accent-content"
            onclick="document.getElementById('blockSlotModal').showModal()">
        <i data-lucide="lock" class="w-4 h-4"></i> Khóa khung giờ / Đặt trực tiếp
    </button>
</div>

<%-- Modal khóa khung giờ bảo trì hoặc khách đặt trực tiếp --%>
<dialog id="blockSlotModal" class="modal">
    <div class="modal-box">
        <h3 class="font-bold text-lg mb-3">Khóa khung giờ sân</h3>
        <form method="post" action="${pageContext.request.contextPath}/owner/bookings" class="space-y-3">
            <input type="hidden" name="action" value="block">
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Chọn sân</span></label>
                <select name="fieldId" class="select select-bordered w-full" required>
                    <c:forEach var="f" items="${lstField}">
                        <option value="${f.id}"><c:out value="${f.name}"/> (Sân ${f.size})</option>
                    </c:forEach>
                </select>
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Ngày</span></label>
                <input type="date" name="bookingDate" value="${today}" min="${today}" class="input input-bordered w-full" required>
            </div>
            <div class="grid grid-cols-2 gap-3">
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Giờ bắt đầu</span></label>
                    <select name="startTime" class="select select-bordered w-full" required>
                        <c:forEach begin="5" end="22" var="h">
                            <c:set var="hh" value="${h < 10 ? '0'.concat(h) : h}"/>
                            <option value="${hh}:00">${hh}:00</option>
                            <option value="${hh}:30">${hh}:30</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Giờ kết thúc</span></label>
                    <select name="endTime" class="select select-bordered w-full" required>
                        <c:forEach begin="6" end="23" var="h">
                            <c:set var="hh" value="${h < 10 ? '0'.concat(h) : h}"/>
                            <option value="${hh}:00">${hh}:00</option>
                            <c:if test="${h < 23}"><option value="${hh}:30">${hh}:30</option></c:if>
                        </c:forEach>
                    </select>
                </div>
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Lý do khóa</span></label>
                <input type="text" name="reason" maxlength="200" placeholder="Ví dụ: Khách đặt trực tiếp / Bảo trì mặt cỏ"
                       class="input input-bordered w-full">
            </div>
            <div class="modal-action">
                <button type="button" class="btn btn-ghost" onclick="this.closest('dialog').close()">Hủy</button>
                <button type="submit" class="btn btn-primary">Xác nhận khóa lịch</button>
            </div>
        </form>
    </div>
    <form method="dialog" class="modal-backdrop"><button>Đóng</button></form>
</dialog>

<%-- Bộ lọc theo sân, ngày, trạng thái --%>
<form method="get" action="${pageContext.request.contextPath}/owner/bookings"
      class="card bg-base-100 border border-base-300 shadow-sm p-4 mb-5 grid gap-3 sm:grid-cols-4 items-end">
    <div class="form-control">
        <label class="label py-1"><span class="label-text text-xs font-medium">Sân bóng</span></label>
        <select name="fieldId" class="select select-bordered select-sm w-full">
            <option value="">Tất cả sân</option>
            <c:forEach var="f" items="${lstField}">
                <option value="${f.id}" ${filterFieldId == f.id.toString() ? 'selected' : ''}><c:out value="${f.name}"/></option>
            </c:forEach>
        </select>
    </div>
    <div class="form-control">
        <label class="label py-1"><span class="label-text text-xs font-medium">Ngày đá</span></label>
        <input type="date" name="date" value="${filterDate}" class="input input-bordered input-sm w-full">
    </div>
    <div class="form-control">
        <label class="label py-1"><span class="label-text text-xs font-medium">Trạng thái</span></label>
        <select name="status" class="select select-bordered select-sm w-full">
            <option value="">Tất cả trạng thái</option>
            <option value="PENDING" ${filterStatus == 'PENDING' ? 'selected' : ''}>Chờ thanh toán</option>
            <option value="CONFIRMED" ${filterStatus == 'CONFIRMED' ? 'selected' : ''}>Đã xác nhận</option>
            <option value="COMPLETED" ${filterStatus == 'COMPLETED' ? 'selected' : ''}>Đã đá xong</option>
            <option value="CANCELLED" ${filterStatus == 'CANCELLED' ? 'selected' : ''}>Đã hủy</option>
        </select>
    </div>
    <div class="flex gap-2">
        <button type="submit" class="btn btn-primary btn-sm flex-1"><i data-lucide="filter" class="w-4 h-4"></i> Lọc</button>
        <a href="${pageContext.request.contextPath}/owner/bookings" class="btn btn-ghost btn-sm">Xóa lọc</a>
    </div>
</form>

<div class="card bg-base-100 border border-base-300 shadow-sm overflow-x-auto">
    <table class="table">
        <thead>
            <tr><th>Mã lịch</th><th>Khách</th><th>Sân</th><th>Ngày / giờ</th><th>Tổng tiền</th><th>Trạng thái</th><th>Thao tác</th></tr>
        </thead>
        <tbody>
            <c:forEach var="b" items="${lstBooking}">
                <tr>
                    <td class="font-mono font-semibold">${b.bookingCode}</td>
                    <td>
                        <div class="font-medium"><c:out value="${b.userName}"/></div>
                        <c:if test="${not empty b.note}">
                            <div class="text-xs opacity-60 max-w-48 truncate" title="<c:out value='${b.note}'/>"><c:out value="${b.note}"/></div>
                        </c:if>
                    </td>
                    <td><c:out value="${b.fieldName}"/></td>
                    <td class="whitespace-nowrap"><fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy"/> · ${b.startTime.toString().substring(0,5)}–${b.endTime.toString().substring(0,5)}</td>
                    <td class="font-semibold"><fmt:formatNumber value="${b.totalPrice}" type="number"/>đ</td>
                    <td>
                        <c:choose>
                            <c:when test="${b.status == 'PENDING'}"><span class="badge badge-warning">Chờ thanh toán</span></c:when>
                            <c:when test="${b.status == 'CONFIRMED'}"><span class="badge badge-success">Đã xác nhận</span></c:when>
                            <c:when test="${b.status == 'COMPLETED'}"><span class="badge badge-info">Đã đá xong</span></c:when>
                            <c:when test="${b.status == 'CANCELLED'}"><span class="badge badge-error">Đã hủy</span></c:when>
                        </c:choose>
                    </td>
                    <td class="whitespace-nowrap space-x-1">
                        <c:if test="${b.status == 'PENDING'}">
                            <form method="post" action="${pageContext.request.contextPath}/owner/bookings" class="inline">
                                <input type="hidden" name="bookingId" value="${b.id}">
                                <input type="hidden" name="action" value="confirmCash">
                                <button type="submit" class="btn btn-xs btn-primary">Thu tiền mặt</button>
                            </form>
                        </c:if>
                        <c:if test="${b.status == 'CONFIRMED'}">
                            <form method="post" action="${pageContext.request.contextPath}/owner/bookings" class="inline">
                                <input type="hidden" name="bookingId" value="${b.id}">
                                <input type="hidden" name="action" value="complete">
                                <button type="submit" class="btn btn-xs btn-success">Hoàn thành</button>
                            </form>
                        </c:if>
                        <c:if test="${b.status == 'PENDING' || b.status == 'CONFIRMED'}">
                            <button type="button" class="btn btn-xs btn-outline btn-error"
                                    onclick="document.getElementById('owner-cancel-${b.id}').showModal()">Hủy</button>
                            <dialog id="owner-cancel-${b.id}" class="modal">
                                <div class="modal-box">
                                    <h3 class="font-bold text-lg mb-2">Hủy lịch ${b.bookingCode}</h3>
                                    <form method="post" action="${pageContext.request.contextPath}/owner/bookings" class="space-y-3">
                                        <input type="hidden" name="bookingId" value="${b.id}">
                                        <input type="hidden" name="action" value="cancel">
                                        <div class="form-control">
                                            <label class="label"><span class="label-text font-medium">Lý do hủy (gửi thông báo tới khách)</span></label>
                                            <input type="text" name="reason" maxlength="200" placeholder="Ví dụ: Sân bảo trì đột xuất do thời tiết"
                                                   class="input input-bordered w-full" required>
                                        </div>
                                        <div class="modal-action">
                                            <button type="button" class="btn btn-ghost" onclick="this.closest('dialog').close()">Đóng</button>
                                            <button type="submit" class="btn btn-error">Xác nhận hủy</button>
                                        </div>
                                    </form>
                                </div>
                                <form method="dialog" class="modal-backdrop"><button>Đóng</button></form>
                            </dialog>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
    <c:if test="${empty lstBooking}">
        <div class="p-8 text-center opacity-70">Không có lịch đặt nào khớp điều kiện.</div>
    </c:if>
</div>

</t:dashboard-layout>
