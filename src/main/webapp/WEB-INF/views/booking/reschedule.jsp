<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<a href="${ctx}/my-bookings" class="inline-flex items-center gap-1.5 text-sm font-semibold text-[var(--ks-text-muted)] hover:text-[#16A34A] transition-colors mb-5">
    <i data-lucide="arrow-left" class="w-4 h-4"></i> Quay lại lịch của tôi
</a>

<div class="max-w-3xl mx-auto">
    <form method="post" action="${ctx}/booking/reschedule" class="ks-card overflow-hidden">
        <div class="px-6 py-4 bg-[#0B1220] text-white flex flex-wrap items-center justify-between gap-2">
            <div>
                <div class="text-[11px] font-bold uppercase tracking-widest text-[#22C55E]">Reschedule Match</div>
                <h1 class="font-display text-2xl sm:text-3xl font-extrabold uppercase tracking-tight">
                    Đổi lịch <span class="text-[#22C55E] ks-num">${booking.bookingCode}</span>
                </h1>
            </div>
            <span class="ks-badge-metal ks-badge-metal-${field.size}">SÂN ${field.size}</span>
        </div>

        <div class="p-6 space-y-5">
            <div class="rounded-xl p-4 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] text-sm ks-num">
                <div class="text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Lịch hiện tại</div>
                <div class="font-semibold">
                    <c:out value="${field.name}"/> ·
                    <fmt:formatDate value="${booking.bookingDate}" pattern="dd/MM/yyyy"/> ·
                    <span class="text-[#16A34A]">${booking.startTime.toString().substring(0,5)}–${booking.endTime.toString().substring(0,5)}</span>
                </div>
            </div>

            <input type="hidden" name="bookingId" value="${booking.id}">
            <input type="hidden" id="startTime" name="startTime">
            <input type="hidden" id="endTime" name="endTime">

            <div>
                <label class="block text-sm font-bold mb-1.5">Ngày mới</label>
                <input type="date" id="bookingDate" name="bookingDate" value="${booking.bookingDate}"
                       min="${today}" class="ks-input w-full sm:w-64 ks-num" required>
            </div>

            <div class="space-y-2">
                <label class="block text-sm font-bold">Giờ mới (bấm ô bắt đầu, rồi bấm ô kết thúc)</label>
                <div id="slotGrid" class="slot-grid"></div>
                <p id="slotSummary" class="text-sm font-medium pt-1"></p>
            </div>

            <p class="text-xs text-[var(--ks-text-muted)] bg-[var(--ks-surface-alt)] p-3 rounded-lg border border-[var(--ks-border)]">
                Chỉ đổi được khi còn trên 6 tiếng trước giờ đá cũ. Tổng tiền sẽ tính lại theo khung giờ mới, dịch vụ đi kèm giữ nguyên.
            </p>

            <button type="submit" class="ks-btn ks-btn-primary ks-btn-lg w-full sm:w-auto font-display uppercase tracking-wider text-base">
                <i data-lucide="calendar-sync" class="w-5 h-5"></i> Xác nhận đổi lịch
            </button>
        </div>
    </form>
</div>

<script src="${ctx}/assets/js/slot-picker.js?v=2"></script>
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
        contextPath: '${ctx}'
    });
</script>

<jsp:include page="../layout/footer.jsp"/>
