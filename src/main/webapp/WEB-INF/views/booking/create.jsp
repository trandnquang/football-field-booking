<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="fallbackIdx" value="${(field.id % 6) + 1}"/>
<c:set var="fallbackImg" value="${ctx}/assets/img/fields/pitch-${fallbackIdx}.jpg"/>

<a href="${ctx}/fields/detail?id=${field.id}" class="inline-flex items-center gap-1.5 text-sm font-semibold text-[var(--ks-text-muted)] hover:text-[#16A34A] transition-colors mb-5">
    <i data-lucide="arrow-left" class="w-4 h-4"></i> Quay lại chi tiết sân
</a>

<div class="grid gap-6 lg:grid-cols-[1fr_380px] items-start">
    <form method="post" action="${ctx}/booking/create" class="ks-card overflow-hidden">
        <div class="px-6 py-4 bg-[#0B1220] text-white flex flex-wrap items-center justify-between gap-2">
            <div>
                <div class="text-[11px] font-bold uppercase tracking-widest text-[#22C55E]">Matchday Booking</div>
                <h1 class="font-display text-2xl sm:text-3xl font-extrabold uppercase tracking-tight">
                    Đặt sân: <c:out value="${field.name}"/>
                </h1>
            </div>
            <span class="ks-badge-metal ks-badge-metal-${field.size}">SÂN ${field.size}</span>
        </div>

        <div class="p-6 space-y-6">
            <input type="hidden" name="fieldId" value="${field.id}">
            <input type="hidden" id="startTime" name="startTime" value="${selStart}">
            <input type="hidden" id="endTime" name="endTime" value="${selEnd}">

            <%-- Bước 1: Ngày đá --%>
            <div class="space-y-2">
                <label class="block text-sm font-bold flex items-center gap-2">
                    <span class="w-6 h-6 rounded-md bg-[#16A34A] text-white font-display text-sm font-extrabold inline-flex items-center justify-center ks-num">1</span>
                    <span>Chọn ngày đá</span>
                </label>
                <input type="date" id="bookingDate" name="bookingDate"
                       value="${empty selDate ? today : selDate}" min="${today}"
                       class="ks-input w-full sm:w-64 ks-num" required>
            </div>

            <%-- Bước 2: Lưới ô giờ 30 phút --%>
            <div class="space-y-2.5 pt-2 border-t border-[var(--ks-border)]">
                <label class="block text-sm font-bold flex items-center gap-2">
                    <span class="w-6 h-6 rounded-md bg-[#16A34A] text-white font-display text-sm font-extrabold inline-flex items-center justify-center ks-num">2</span>
                    <span>Chọn khung giờ (bấm ô bắt đầu, rồi bấm ô kết thúc)</span>
                </label>

                <div class="flex flex-wrap gap-3 text-xs font-semibold text-[var(--ks-text-secondary)]">
                    <span class="flex items-center gap-1.5"><span class="w-3.5 h-3.5 rounded bg-emerald-500/20 border border-emerald-500/50"></span> Trống giờ thường</span>
                    <span class="flex items-center gap-1.5"><span class="w-3.5 h-3.5 rounded bg-orange-500/20 border border-orange-500"></span> Giờ vàng 17:00–21:00</span>
                    <span class="flex items-center gap-1.5"><span class="w-3.5 h-3.5 rounded bg-slate-400/35 border border-slate-400/60"></span> Đã đặt / bảo trì / đã qua</span>
                    <span class="flex items-center gap-1.5"><span class="w-3.5 h-3.5 rounded bg-[#16A34A]"></span> Đang chọn</span>
                </div>

                <div id="slotGrid" class="slot-grid pt-1"></div>
                <p id="slotSummary" class="text-sm font-medium pt-1"></p>
            </div>

            <%-- Bước 3: Dịch vụ đi kèm --%>
            <c:if test="${not empty lstService}">
                <div class="space-y-2.5 pt-2 border-t border-[var(--ks-border)]">
                    <label class="block text-sm font-bold flex items-center gap-2">
                        <span class="w-6 h-6 rounded-md bg-[#16A34A] text-white font-display text-sm font-extrabold inline-flex items-center justify-center ks-num">3</span>
                        <span>Dịch vụ đi kèm (tùy chọn)</span>
                    </label>
                    <div class="grid gap-2.5 sm:grid-cols-2">
                        <c:forEach var="s" items="${lstService}">
                            <label class="flex items-center gap-3 border border-[var(--ks-border)] bg-[var(--ks-surface-alt)] rounded-xl px-3.5 py-2.5 cursor-pointer hover:border-[#16A34A] transition-colors">
                                <input type="checkbox" name="serviceId" value="${s.id}"
                                       class="w-4 h-4 rounded accent-[#16A34A] service-check" data-price="${s.price}">
                                <span class="flex-1 text-sm font-medium"><c:out value="${s.name}"/></span>
                                <span class="font-display text-base font-bold text-[#16A34A] ks-num"><fmt:formatNumber value="${s.price}" type="number"/>đ</span>
                            </label>
                        </c:forEach>
                    </div>
                </div>
            </c:if>

            <%-- Bước 4: Đặt cố định theo tuần & Ghi chú --%>
            <div class="grid gap-4 sm:grid-cols-2 pt-2 border-t border-[var(--ks-border)]">
                <div class="space-y-1.5">
                    <label class="block text-sm font-bold flex items-center gap-2">
                        <span class="w-6 h-6 rounded-md bg-[#0B1220] text-white font-display text-sm font-extrabold inline-flex items-center justify-center ks-num">${empty lstService ? '3' : '4'}</span>
                        <span>Đặt cố định theo tuần</span>
                    </label>
                    <select id="repeatWeeks" name="repeatWeeks" class="ks-select w-full">
                        <option value="1">Chỉ đặt 1 buổi</option>
                        <c:forEach begin="2" end="8" var="w">
                            <option value="${w}">Lặp lại ${w} tuần (cùng thứ, cùng giờ)</option>
                        </c:forEach>
                    </select>
                    <p class="text-xs text-[var(--ks-text-muted)]">Nếu có buổi nào trùng lịch, hệ thống sẽ báo rõ và không tạo buổi nào.</p>
                </div>

                <div class="space-y-1.5">
                    <label class="block text-sm font-bold">Ghi chú cho chủ sân</label>
                    <input type="text" name="note" maxlength="255" placeholder="Ví dụ: FC Anh Em, 10 người"
                           class="ks-input w-full">
                </div>
            </div>

            <div class="pt-2 space-y-2">
                <button type="submit" class="ks-btn ks-btn-peak ks-btn-lg w-full sm:w-auto font-display uppercase tracking-wider text-base">
                    <i data-lucide="calendar-check" class="w-5 h-5"></i> Xác nhận đặt sân
                </button>
                <p class="text-xs text-[var(--ks-text-muted)]">
                    Sau khi đặt, bạn sẽ được chuyển sang trang thanh toán. Lịch chỉ được xác nhận chính thức sau khi hoàn tất thanh toán.
                </p>
            </div>
        </div>
    </form>

    <%-- TÓM TẮT ĐƠN ĐẶT SÂN STICKY BÊN PHẢI --%>
    <aside class="ks-card overflow-hidden lg:sticky lg:top-20">
        <div class="relative bg-[#0B1220]">
            <img src="${empty field.imageUrl ? fallbackImg : field.imageUrl}"
                 data-fallback="${fallbackImg}"
                 onerror="imgFallback(this)" class="field-img" alt="<c:out value='${field.name}'/>">
            <div class="absolute inset-0 bg-gradient-to-t from-[#0B1220]/85 via-transparent to-transparent"></div>
            <div class="absolute bottom-3 left-4 right-4 text-white">
                <h2 class="font-bold text-base leading-tight"><c:out value="${field.name}"/></h2>
                <p class="text-xs text-slate-300 truncate"><c:out value="${field.address}"/>, <c:out value="${field.district}"/></p>
            </div>
        </div>

        <div class="p-5 space-y-4 ks-num">
            <div class="text-sm space-y-2">
                <div class="flex justify-between gap-2">
                    <span class="text-[var(--ks-text-muted)]">Ngày đá</span>
                    <b id="summaryDate">${empty selDate ? today : selDate}</b>
                </div>
                <div class="flex justify-between gap-2">
                    <span class="text-[var(--ks-text-muted)]">Khung giờ</span>
                    <b id="summaryRange">Chưa chọn</b>
                </div>
                <div id="breakdownRowNormal" class="hidden flex justify-between gap-2 text-xs text-emerald-700 dark:text-emerald-400">
                    <span id="normalMinutesLabel">Giờ thường</span>
                    <b id="normalPriceTotal">0đ</b>
                </div>
                <div id="breakdownRowPeak" class="hidden flex justify-between gap-2 text-xs text-orange-700 dark:text-orange-400">
                    <span id="peakMinutesLabel">Giờ vàng 17h–21h</span>
                    <b id="peakPriceTotal">0đ</b>
                </div>
                <div class="flex justify-between gap-2">
                    <span class="text-[var(--ks-text-muted)]">Tiền sân (1 buổi)</span>
                    <b id="fieldPriceTotal">0đ</b>
                </div>
                <div class="flex justify-between gap-2">
                    <span class="text-[var(--ks-text-muted)]">Dịch vụ đi kèm</span>
                    <b id="serviceTotal">0đ</b>
                </div>
                <div class="flex justify-between gap-2">
                    <span class="text-[var(--ks-text-muted)]">Số buổi</span>
                    <b id="summaryWeeks">1 buổi</b>
                </div>
            </div>

            <div class="border-t border-[var(--ks-border)] pt-3 flex justify-between items-baseline">
                <span class="font-bold text-sm uppercase tracking-wider text-[var(--ks-text-muted)]">Tổng tạm tính</span>
                <span id="grandTotal" class="font-display text-3xl font-extrabold text-[#16A34A]">0đ</span>
            </div>

            <ul class="text-xs space-y-1.5 text-[var(--ks-text-muted)] bg-[var(--ks-surface-alt)] rounded-xl p-3 border border-[var(--ks-border)]">
                <li class="flex gap-2"><i data-lucide="info" class="w-4 h-4 text-[#16A34A] shrink-0"></i> Hủy trước 12h: hoàn 100% · 6–12h: hoàn 50% · &lt; 6h: không hoàn</li>
                <li class="flex gap-2"><i data-lucide="info" class="w-4 h-4 text-[#16A34A] shrink-0"></i> Đổi lịch miễn phí khi còn trên 6 tiếng trước giờ đá</li>
            </ul>
        </div>
    </aside>
</div>

<%-- Thanh tóm tắt cố định dưới đáy trên điện thoại --%>
<div class="fixed bottom-0 inset-x-0 z-30 bg-[var(--ks-surface)] border-t border-[var(--ks-border)] px-4 py-3 flex items-center justify-between gap-3 lg:hidden shadow-2xl ks-num">
    <div>
        <div class="text-xs text-[var(--ks-text-muted)]">Tổng tạm tính (<span id="mobileWeeks">1</span> buổi)</div>
        <div id="mobileGrandTotal" class="font-display text-2xl font-extrabold text-[#16A34A] leading-none">0đ</div>
    </div>
    <button type="button" onclick="document.querySelector('form[action*=booking\\/create]').requestSubmit()"
            class="ks-btn ks-btn-peak">
        <i data-lucide="calendar-check" class="w-4 h-4"></i> Đặt sân ngay
    </button>
</div>
<div class="h-16 lg:hidden"></div>

<script src="${ctx}/assets/js/slot-picker.js?v=2"></script>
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
        contextPath: '${ctx}',
        onSelect: function (start, end, fieldPrice, breakdown) {
            currentFieldPrice = fieldPrice || 0;
            var rangeEl = document.getElementById('summaryRange');
            var dateEl = document.getElementById('summaryDate');
            var dateInput = document.getElementById('bookingDate');
            if (dateEl && dateInput) dateEl.textContent = dateInput.value;
            if (rangeEl) {
                rangeEl.textContent = (start && end) ? (start + ' – ' + end) : 'Chưa chọn';
            }
            var rowN = document.getElementById('breakdownRowNormal');
            var rowP = document.getElementById('breakdownRowPeak');
            if (breakdown && breakdown.normalMinutes > 0) {
                rowN.classList.remove('hidden');
                document.getElementById('normalMinutesLabel').textContent = '• Giờ thường (' + breakdown.normalMinutes + ' phút)';
                document.getElementById('normalPriceTotal').textContent = formatVND(breakdown.normalTotal);
            } else if (rowN) {
                rowN.classList.add('hidden');
            }
            if (breakdown && breakdown.peakMinutes > 0) {
                rowP.classList.remove('hidden');
                document.getElementById('peakMinutesLabel').textContent = '• Giờ vàng (' + breakdown.peakMinutes + ' phút)';
                document.getElementById('peakPriceTotal').textContent = formatVND(breakdown.peakTotal);
            } else if (rowP) {
                rowP.classList.add('hidden');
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
