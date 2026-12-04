<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<a href="${pageContext.request.contextPath}/fields/detail?id=${field.id}" class="link link-hover text-sm flex items-center gap-1 mb-4">
    <i data-lucide="arrow-left" class="w-4 h-4"></i> Quay lại chi tiết sân
</a>

<div class="grid gap-6 lg:grid-cols-[1fr_360px] items-start">
    <form method="post" action="${pageContext.request.contextPath}/booking/create"
          class="card bg-base-100 shadow-sm">
        <div class="card-body gap-5">
            <h1 class="text-2xl font-extrabold">Đặt sân: <c:out value="${field.name}"/></h1>
            <input type="hidden" name="fieldId" value="${field.id}">
            <input type="hidden" id="startTime" name="startTime" value="${selStart}">
            <input type="hidden" id="endTime" name="endTime" value="${selEnd}">

            <div class="form-control">
                <label class="label"><span class="label-text font-semibold">1. Chọn ngày đá</span></label>
                <input type="date" id="bookingDate" name="bookingDate"
                       value="${empty selDate ? today : selDate}" min="${today}"
                       class="input input-bordered w-full sm:w-64" required>
            </div>

            <div class="form-control">
                <label class="label"><span class="label-text font-semibold">2. Chọn giờ (bấm ô bắt đầu, rồi ô kết thúc)</span></label>
                <div class="flex flex-wrap gap-3 text-xs mb-2">
                    <span class="flex items-center gap-1"><span class="inline-block w-3 h-3 rounded bg-primary/15 border border-primary/40"></span> Trống giờ thường</span>
                    <span class="flex items-center gap-1"><span class="inline-block w-3 h-3 rounded bg-accent/15 border border-accent"></span> Giờ vàng 17:00–21:00</span>
                    <span class="flex items-center gap-1"><span class="inline-block w-3 h-3 rounded bg-base-300"></span> Đã đặt / bảo trì / đã qua</span>
                    <span class="flex items-center gap-1"><span class="inline-block w-3 h-3 rounded bg-primary"></span> Đang chọn</span>
                </div>
                <div id="slotGrid" class="slot-grid"></div>
                <p id="slotSummary" class="text-sm mt-3 font-medium"></p>
            </div>

            <c:if test="${not empty lstService}">
                <div class="form-control">
                    <label class="label"><span class="label-text font-semibold">3. Dịch vụ đi kèm (tùy chọn)</span></label>
                    <div class="grid gap-2 sm:grid-cols-2">
                        <c:forEach var="s" items="${lstService}">
                            <label class="flex items-center gap-3 border border-base-300 rounded-xl px-3 py-2 cursor-pointer hover:border-primary">
                                <input type="checkbox" name="serviceId" value="${s.id}"
                                       class="checkbox checkbox-primary service-check" data-price="${s.price}">
                                <span class="flex-1"><c:out value="${s.name}"/></span>
                                <span class="font-semibold text-sm"><fmt:formatNumber value="${s.price}" type="number"/>đ</span>
                            </label>
                        </c:forEach>
                    </div>
                </div>
            </c:if>

            <div class="form-control">
                <label class="label"><span class="label-text font-semibold">4. Đặt cố định theo tuần</span></label>
                <select id="repeatWeeks" name="repeatWeeks" class="select select-bordered w-full sm:w-64">
                    <option value="1">Chỉ đặt 1 buổi</option>
                    <c:forEach begin="2" end="8" var="w">
                        <option value="${w}">Lặp lại ${w} tuần (cùng thứ, cùng giờ)</option>
                    </c:forEach>
                </select>
                <label class="label"><span class="label-text-alt opacity-70">Nếu có buổi nào trùng lịch, hệ thống sẽ báo rõ và không tạo buổi nào.</span></label>
            </div>

            <div class="form-control">
                <label class="label"><span class="label-text font-semibold">Ghi chú cho chủ sân</span></label>
                <input type="text" name="note" maxlength="255" placeholder="Ví dụ: FC Anh Em, 10 người"
                       class="input input-bordered w-full">
            </div>

            <button type="submit" class="btn btn-accent text-accent-content btn-lg w-full sm:w-auto">
                <i data-lucide="calendar-check" class="w-5 h-5"></i> Xác nhận đặt sân
            </button>
            <p class="text-xs opacity-60">Sau khi đặt, bạn sẽ được chuyển sang trang thanh toán. Lịch chỉ được xác nhận sau khi thanh toán.</p>
        </div>
    </form>

    <%-- Tóm tắt đơn đặt sân (sticky bên phải trên desktop) --%>
    <aside class="card bg-base-100 border border-base-300 shadow-sm lg:sticky lg:top-24">
        <figure>
            <img src="${empty field.imageUrl ? pageContext.request.contextPath.concat('/assets/img/field-placeholder.svg') : field.imageUrl}"
                 data-fallback="${pageContext.request.contextPath}/assets/img/field-placeholder.svg"
                 onerror="imgFallback(this)" class="field-img" alt="${field.name}">
        </figure>
        <div class="card-body gap-3">
            <h2 class="font-bold"><c:out value="${field.name}"/></h2>
            <p class="text-sm opacity-70"><c:out value="${field.address}"/>, <c:out value="${field.district}"/></p>
            <div class="text-sm space-y-1.5">
                <div class="flex justify-between"><span class="opacity-75">Khung giờ</span><b id="summaryRange">Chưa chọn</b></div>
                <div class="flex justify-between"><span class="opacity-75">Tiền sân (1 buổi)</span><b id="fieldPriceTotal">0đ</b></div>
                <div class="flex justify-between"><span class="opacity-75">Dịch vụ đã chọn</span><b id="serviceTotal">0đ</b></div>
                <div class="flex justify-between"><span class="opacity-75">Số buổi</span><b id="summaryWeeks">1 buổi</b></div>
            </div>
            <div class="divider my-1"></div>
            <div class="flex justify-between items-baseline">
                <span class="font-semibold">Tổng cộng</span>
                <span id="grandTotal" class="text-xl font-extrabold text-primary">0đ</span>
            </div>
            <ul class="text-xs space-y-1 opacity-75 mt-1">
                <li class="flex gap-2"><i data-lucide="info" class="w-4 h-4 shrink-0"></i> Hủy trước 12h: hoàn 100% · 6–12h: hoàn 50% · dưới 6h: không hoàn</li>
                <li class="flex gap-2"><i data-lucide="info" class="w-4 h-4 shrink-0"></i> Đổi lịch miễn phí khi còn trên 6 tiếng trước giờ đá</li>
            </ul>
        </div>
    </aside>
</div>

<%-- Thanh tóm tắt cố định dưới đáy trên điện thoại --%>
<div class="fixed bottom-0 inset-x-0 z-30 bg-base-100 border-t border-base-300 px-4 py-3 flex items-center justify-between gap-3 lg:hidden">
    <div>
        <div class="text-xs opacity-70">Tổng tạm tính (<span id="mobileWeeks">1</span> buổi)</div>
        <div id="mobileGrandTotal" class="text-lg font-extrabold text-primary">0đ</div>
    </div>
    <button type="button" onclick="document.querySelector('form[action*=booking\\/create]').requestSubmit()"
            class="btn btn-primary">
        <i data-lucide="calendar-check" class="w-4 h-4"></i> Đặt sân ngay
    </button>
</div>
<div class="h-20 lg:hidden"></div>

<script src="${pageContext.request.contextPath}/assets/js/slot-picker.js"></script>
<script>
    var currentFieldPrice = 0;
    function refreshTotals() {
        var serviceSum = 0;
        document.querySelectorAll('.service-check:checked').forEach(function (c) {
            serviceSum += parseInt(c.getAttribute('data-price'), 10);
        });
        var weeksEl = document.getElementById('repeatWeeks');
        var weeks = weeksEl ? parseInt(weeksEl.value, 10) || 1 : 1;
        var grand = (currentFieldPrice + serviceSum) * weeks;

        document.getElementById('fieldPriceTotal').textContent = formatVND(currentFieldPrice);
        document.getElementById('serviceTotal').textContent = formatVND(serviceSum);
        document.getElementById('summaryWeeks').textContent = weeks + ' buổi';
        document.getElementById('grandTotal').textContent = formatVND(grand);
        var mw = document.getElementById('mobileWeeks');
        var mg = document.getElementById('mobileGrandTotal');
        if (mw) mw.textContent = weeks;
        if (mg) mg.textContent = formatVND(grand);
    }

    initSlotPicker({
        gridId: 'slotGrid',
        dateId: 'bookingDate',
        startId: 'startTime',
        endId: 'endTime',
        summaryId: 'slotSummary',
        fieldId: ${field.id},
        priceNormal: ${field.priceNormal},
        pricePeak: ${field.pricePeak},
        contextPath: '${pageContext.request.contextPath}',
        onSelect: function (start, end, fieldPrice) {
            currentFieldPrice = fieldPrice || 0;
            var rangeEl = document.getElementById('summaryRange');
            if (rangeEl) {
                rangeEl.textContent = (start && end) ? (start + ' – ' + end) : 'Chưa chọn';
            }
            refreshTotals();
        }
    });
    document.querySelectorAll('.service-check').forEach(function (cb) {
        cb.addEventListener('change', refreshTotals);
    });
    var rw = document.getElementById('repeatWeeks');
    if (rw) rw.addEventListener('change', refreshTotals);
</script>

<jsp:include page="../layout/footer.jsp"/>
