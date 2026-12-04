<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<a href="${pageContext.request.contextPath}/my-bookings" class="link link-hover text-sm flex items-center gap-1 mb-4">
    <i data-lucide="arrow-left" class="w-4 h-4"></i> Quay lại lịch của tôi
</a>

<div class="max-w-3xl mx-auto">
    <form method="post" action="${pageContext.request.contextPath}/booking/reschedule" class="card bg-base-100 shadow-sm">
        <div class="card-body gap-5">
            <h1 class="text-2xl font-extrabold">Đổi lịch ${booking.bookingCode}</h1>
            <p class="opacity-70">
                Lịch hiện tại: <b><c:out value="${field.name}"/></b> ·
                <fmt:formatDate value="${booking.bookingDate}" pattern="dd/MM/yyyy"/> ·
                ${booking.startTime.toString().substring(0,5)}–${booking.endTime.toString().substring(0,5)}
            </p>
            <input type="hidden" name="bookingId" value="${booking.id}">
            <input type="hidden" id="startTime" name="startTime">
            <input type="hidden" id="endTime" name="endTime">

            <div class="form-control">
                <label class="label"><span class="label-text font-semibold">Ngày mới</span></label>
                <input type="date" id="bookingDate" name="bookingDate" value="${booking.bookingDate}"
                       min="${today}" class="input input-bordered w-full sm:w-64" required>
            </div>

            <div class="form-control">
                <label class="label"><span class="label-text font-semibold">Giờ mới (bấm ô bắt đầu, rồi ô kết thúc)</span></label>
                <div id="slotGrid" class="slot-grid"></div>
                <p id="slotSummary" class="text-sm mt-3 font-medium"></p>
            </div>

            <p class="text-xs opacity-60">Chỉ đổi được khi còn trên 6 tiếng trước giờ đá cũ. Tổng tiền sẽ tính lại theo khung giờ mới, dịch vụ đi kèm giữ nguyên.</p>
            <button type="submit" class="btn btn-primary btn-lg w-full sm:w-auto">
                <i data-lucide="calendar-sync" class="w-5 h-5"></i> Xác nhận đổi lịch
            </button>
        </div>
    </form>
</div>

<script src="${pageContext.request.contextPath}/assets/js/slot-picker.js"></script>
<script>
    initSlotPicker({
        gridId: 'slotGrid',
        dateId: 'bookingDate',
        startId: 'startTime',
        endId: 'endTime',
        summaryId: 'slotSummary',
        fieldId: ${field.id},
        priceNormal: ${field.priceNormal},
        pricePeak: ${field.pricePeak},
        contextPath: '${pageContext.request.contextPath}'
    });
</script>

<jsp:include page="../layout/footer.jsp"/>
