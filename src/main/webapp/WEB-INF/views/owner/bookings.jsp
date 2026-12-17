<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="bookings">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="flex flex-wrap items-center justify-between gap-3 mb-6">
    <div>
        <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Schedule Operations</div>
        <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Lịch đặt tại sân của tôi</h1>
        <p class="text-sm text-[var(--ks-text-muted)]">Quản lý đơn đặt, xác nhận thu tiền mặt và khóa nhanh khung giờ bảo trì / khách đặt trực tiếp.</p>
    </div>
    <button type="button" class="ks-btn ks-btn-peak"
            onclick="document.getElementById('blockSlotModal').showModal()">
        <i data-lucide="lock" class="w-4 h-4"></i> Khóa khung giờ / Đặt trực tiếp
    </button>
</div>

<%-- Modal khóa khung giờ bảo trì hoặc khách đặt trực tiếp --%>
<dialog id="blockSlotModal" class="ks-modal">
    <div class="p-6 space-y-4">
        <div class="flex items-center justify-between">
            <h3 class="font-display text-2xl font-extrabold uppercase">Khóa khung giờ sân</h3>
            <button type="button" onclick="this.closest('dialog').close()" class="p-1 rounded-lg hover:bg-[var(--ks-surface-muted)]">
                <i data-lucide="x" class="w-4 h-4"></i>
            </button>
        </div>
        <form method="post" action="${ctx}/owner/bookings" class="space-y-3.5">
            <input type="hidden" name="action" value="block">
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Chọn sân</label>
                <select name="fieldId" class="ks-select w-full" required>
                    <c:forEach var="f" items="${lstField}">
                        <option value="${f.id}"><c:out value="${f.name}"/> (Sân ${f.size})</option>
                    </c:forEach>
                </select>
            </div>
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Ngày</label>
                <input type="date" name="bookingDate" value="${today}" min="${today}" class="ks-input w-full ks-num" required>
            </div>
            <div class="grid grid-cols-2 gap-3">
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Giờ bắt đầu</label>
                    <select name="startTime" class="ks-select w-full ks-num" required>
                        <c:forEach begin="5" end="22" var="h">
                            <c:set var="hh" value="${h < 10 ? '0'.concat(h) : h}"/>
                            <option value="${hh}:00">${hh}:00</option>
                            <option value="${hh}:30">${hh}:30</option>
                        </c:forEach>
                    </select>
                </div>
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Giờ kết thúc</label>
                    <select name="endTime" class="ks-select w-full ks-num" required>
                        <c:forEach begin="6" end="23" var="h">
                            <c:set var="hh" value="${h < 10 ? '0'.concat(h) : h}"/>
                            <option value="${hh}:00">${hh}:00</option>
                            <c:if test="${h < 23}"><option value="${hh}:30">${hh}:30</option></c:if>
                        </c:forEach>
                    </select>
                </div>
            </div>
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Lý do khóa</label>
                <input type="text" name="reason" maxlength="200" placeholder="Ví dụ: Khách đặt trực tiếp / Bảo trì mặt cỏ"
                       class="ks-input w-full">
            </div>
            <div class="flex justify-end gap-2 pt-2">
                <button type="button" class="ks-btn ks-btn-outline" onclick="this.closest('dialog').close()">Hủy</button>
                <button type="submit" class="ks-btn ks-btn-primary">Xác nhận khóa lịch</button>
            </div>
        </form>
    </div>
</dialog>

<%-- Bộ lọc theo sân, ngày, trạng thái --%>
<form method="get" action="${ctx}/owner/bookings"
      class="ks-card p-4 mb-5 grid gap-3 sm:grid-cols-4 items-end">
    <div>
        <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Sân bóng</label>
        <select name="fieldId" class="ks-select ks-select-sm w-full">
            <option value="">Tất cả sân</option>
            <c:forEach var="f" items="${lstField}">
                <option value="${f.id}" ${filterFieldId == f.id.toString() ? 'selected' : ''}><c:out value="${f.name}"/></option>
            </c:forEach>
        </select>
    </div>
    <div>
        <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Ngày đá</label>
        <input type="date" name="date" value="${filterDate}" class="ks-input ks-input-sm w-full ks-num">
    </div>
    <div>
        <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Trạng thái</label>
        <select name="status" class="ks-select ks-select-sm w-full">
            <option value="">Tất cả trạng thái</option>
            <option value="PENDING" ${filterStatus == 'PENDING' ? 'selected' : ''}>Chờ thanh toán</option>
            <option value="CONFIRMED" ${filterStatus == 'CONFIRMED' ? 'selected' : ''}>Đã xác nhận</option>
            <option value="COMPLETED" ${filterStatus == 'COMPLETED' ? 'selected' : ''}>Đã đá xong</option>
            <option value="CANCELLED" ${filterStatus == 'CANCELLED' ? 'selected' : ''}>Đã hủy</option>
        </select>
    </div>
    <div class="flex gap-2">
        <button type="submit" class="ks-btn ks-btn-primary ks-btn-sm flex-1 justify-center">
            <i data-lucide="filter" class="w-4 h-4"></i> Lọc
        </button>
        <a href="${ctx}/owner/bookings" class="ks-btn ks-btn-outline ks-btn-sm">Xóa lọc</a>
    </div>
</form>

<div class="ks-card overflow-hidden">
    <div class="ks-table-wrap">
        <table class="ks-table ks-num">
            <thead>
                <tr>
                    <th>Mã lịch</th>
                    <th>Khách</th>
                    <th>Sân</th>
                    <th>Ngày / giờ</th>
                    <th>Tổng tiền</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="b" items="${lstBooking}">
                    <tr>
                        <td class="font-mono font-bold">${b.bookingCode}</td>
                        <td>
                            <div class="font-semibold"><c:out value="${b.userName}"/></div>
                            <c:if test="${not empty b.note}">
                                <div class="text-xs text-[var(--ks-text-muted)] max-w-48 truncate" title="<c:out value='${b.note}'/>"><c:out value="${b.note}"/></div>
                            </c:if>
                        </td>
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
                        <td class="whitespace-nowrap space-x-1">
                            <c:if test="${b.status == 'PENDING'}">
                                <form method="post" action="${ctx}/owner/bookings" class="inline">
                                    <input type="hidden" name="bookingId" value="${b.id}">
                                    <input type="hidden" name="action" value="confirmCash">
                                    <button type="submit" class="ks-btn ks-btn-primary ks-btn-xs">Thu tiền mặt</button>
                                </form>
                            </c:if>
                            <c:if test="${b.status == 'CONFIRMED'}">
                                <form method="post" action="${ctx}/owner/bookings" class="inline">
                                    <input type="hidden" name="bookingId" value="${b.id}">
                                    <input type="hidden" name="action" value="complete">
                                    <button type="submit" class="ks-btn ks-btn-primary ks-btn-xs">Hoàn thành</button>
                                </form>
                            </c:if>
                            <c:if test="${b.status == 'PENDING' || b.status == 'CONFIRMED'}">
                                <button type="button" class="ks-btn ks-btn-danger-outline ks-btn-xs"
                                        onclick="document.getElementById('owner-cancel-${b.id}').showModal()">Hủy</button>
                                <dialog id="owner-cancel-${b.id}" class="ks-modal">
                                    <div class="p-6 space-y-4">
                                        <div class="flex items-center justify-between">
                                            <h3 class="font-display text-2xl font-extrabold uppercase">Hủy lịch ${b.bookingCode}</h3>
                                            <button type="button" onclick="this.closest('dialog').close()" class="p-1 rounded-lg hover:bg-[var(--ks-surface-muted)]">
                                                <i data-lucide="x" class="w-4 h-4"></i>
                                            </button>
                                        </div>
                                        <form method="post" action="${ctx}/owner/bookings" class="space-y-4">
                                            <input type="hidden" name="bookingId" value="${b.id}">
                                            <input type="hidden" name="action" value="cancel">
                                            <div>
                                                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Lý do hủy (gửi thông báo tới khách)</label>
                                                <input type="text" name="reason" maxlength="200" placeholder="Ví dụ: Sân bảo trì đột xuất do thời tiết"
                                                       class="ks-input w-full" required>
                                            </div>
                                            <div class="flex justify-end gap-2">
                                                <button type="button" class="ks-btn ks-btn-outline" onclick="this.closest('dialog').close()">Đóng</button>
                                                <button type="submit" class="ks-btn ks-btn-danger">Xác nhận hủy</button>
                                            </div>
                                        </form>
                                    </div>
                                </dialog>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
    <c:if test="${empty lstBooking}">
        <div class="p-10 text-center text-[var(--ks-text-muted)]">Không có lịch đặt nào khớp điều kiện.</div>
    </c:if>
</div>

</t:dashboard-layout>
