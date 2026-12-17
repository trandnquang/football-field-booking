<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="max-w-2xl mx-auto space-y-6">
    <div class="flex flex-wrap items-center justify-between gap-2">
        <div>
            <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Match Payment</div>
            <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">
                Thanh toán lịch <span class="text-[#16A34A] ks-num">${booking.bookingCode}</span>
            </h1>
        </div>
        <a href="${ctx}/my-bookings" class="ks-btn ks-btn-outline ks-btn-sm">
            <i data-lucide="arrow-left" class="w-4 h-4"></i> Lịch của tôi
        </a>
    </div>

    <%-- Match Ticket Invoice --%>
    <div class="ks-card border-l-4 ${payment.status == 'PAID' ? 'border-l-[#16A34A]' : 'border-l-[#EAB308]'} overflow-hidden">
        <div class="p-6 space-y-3 text-sm ks-num">
            <div class="flex justify-between gap-2"><span class="text-[var(--ks-text-muted)]">Sân bóng</span><b><c:out value="${booking.fieldName}"/></b></div>
            <div class="flex justify-between gap-2"><span class="text-[var(--ks-text-muted)]">Ngày đá</span><b><fmt:formatDate value="${booking.bookingDate}" pattern="dd/MM/yyyy"/></b></div>
            <div class="flex justify-between gap-2"><span class="text-[var(--ks-text-muted)]">Giờ đá</span><b>${booking.startTime.toString().substring(0,5)} – ${booking.endTime.toString().substring(0,5)}</b></div>
            <c:forEach var="s" items="${lstService}">
                <div class="flex justify-between gap-2 text-xs">
                    <span class="text-[var(--ks-text-muted)]">+ <c:out value="${s.serviceName}"/></span>
                    <span><fmt:formatNumber value="${s.priceSnapshot}" type="number"/>đ</span>
                </div>
            </c:forEach>
            <div class="border-t border-[var(--ks-border)] pt-3 flex justify-between items-baseline">
                <span class="font-bold">Tổng thanh toán</span>
                <span class="font-display text-3xl font-extrabold text-[#16A34A]"><fmt:formatNumber value="${booking.totalPrice}" type="number"/>đ</span>
            </div>
            <div class="flex justify-between items-center pt-1">
                <span class="text-[var(--ks-text-muted)]">Trạng thái</span>
                <c:choose>
                    <c:when test="${payment.status == 'PAID'}"><span class="ks-pill ks-pill-success">Đã thanh toán</span></c:when>
                    <c:otherwise><span class="ks-pill ks-pill-warning">Chưa thanh toán</span></c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <c:choose>
        <c:when test="${payment.status == 'PAID'}">
            <div class="ks-card border-l-4 border-l-[#16A34A] p-5 flex items-center gap-3">
                <span class="w-10 h-10 rounded-xl bg-emerald-500/15 text-[#16A34A] flex items-center justify-center shrink-0">
                    <i data-lucide="circle-check" class="w-6 h-6"></i>
                </span>
                <div class="flex-1">
                    <div class="font-bold">Lịch đã thanh toán và được xác nhận!</div>
                    <div class="text-sm text-[var(--ks-text-muted)]">Hẹn gặp đội bạn tại sân đúng giờ nhé.</div>
                </div>
                <a href="${ctx}/my-bookings" class="ks-btn ks-btn-primary">Về lịch của tôi</a>
            </div>
        </c:when>
        <c:when test="${not empty sepayMerchantId}">
            <div class="ks-card p-6 space-y-4">
                <h2 class="font-display text-2xl font-extrabold uppercase flex items-center gap-2">
                    <i data-lucide="qr-code" class="w-5 h-5 text-[#16A34A]"></i> Thanh toán qua SePay (VietQR)
                </h2>
                <p class="text-sm text-[var(--ks-text-secondary)] ks-num">
                    Quét mã QR bằng app ngân hàng hoặc chuyển khoản với nội dung
                    <b class="font-mono text-[#F97316]">${booking.bookingCode}</b> để hệ thống tự xác nhận.
                    Số tiền: <b><fmt:formatNumber value="${booking.totalPrice}" type="number"/>đ</b>.
                </p>
                <img class="mx-auto w-64 rounded-xl border border-[var(--ks-border)] bg-white p-2"
                     src="https://qr.sepay.vn/img?acc=${sepayMerchantId}&bank=MBBank&amount=${booking.totalPrice}&des=${booking.bookingCode}"
                     alt="Mã QR thanh toán SePay" loading="lazy">
                <p class="text-xs text-[var(--ks-text-muted)] text-center">
                    Sau khi chuyển khoản, SePay sẽ gửi thông báo về Kèo Sân và lịch tự chuyển sang "Đã xác nhận".
                </p>
                <a href="${ctx}/payment?bookingId=${booking.id}" class="ks-btn ks-btn-outline w-full justify-center">
                    <i data-lucide="refresh-cw" class="w-4 h-4"></i> Kiểm tra trạng thái
                </a>
            </div>
        </c:when>
        <c:otherwise>
            <div class="ks-card p-6 space-y-4">
                <h2 class="font-display text-2xl font-extrabold uppercase flex items-center gap-2">
                    <i data-lucide="qr-code" class="w-5 h-5 text-[#16A34A]"></i> Chuyển khoản VietQR
                </h2>
                <div class="grid gap-5 sm:grid-cols-[200px_1fr] items-center bg-[var(--ks-surface-alt)] rounded-xl p-4 border border-[var(--ks-border)]">
                    <img class="w-48 mx-auto rounded-xl border border-[var(--ks-border)] bg-white p-1.5"
                         src="https://img.vietqr.io/image/MB-0901234567-compact2.png?amount=${booking.totalPrice}&addInfo=${booking.bookingCode}&accountName=KEO%20SAN"
                         alt="Mã QR VietQR thanh toán ${booking.bookingCode}" loading="lazy">
                    <div class="text-sm space-y-2 ks-num">
                        <div class="flex justify-between gap-2"><span class="text-[var(--ks-text-muted)]">Ngân hàng</span><b>MB Bank (Quân Đội)</b></div>
                        <div class="flex justify-between gap-2"><span class="text-[var(--ks-text-muted)]">Số tài khoản</span><b class="font-mono">0901234567</b></div>
                        <div class="flex justify-between gap-2"><span class="text-[var(--ks-text-muted)]">Chủ tài khoản</span><b>KEO SAN</b></div>
                        <div class="flex justify-between gap-2"><span class="text-[var(--ks-text-muted)]">Số tiền</span><b class="text-[#16A34A]"><fmt:formatNumber value="${booking.totalPrice}" type="number"/>đ</b></div>
                        <div class="flex justify-between gap-2"><span class="text-[var(--ks-text-muted)]">Nội dung CK</span><b class="font-mono text-[#F97316]">${booking.bookingCode}</b></div>
                    </div>
                </div>
                <p class="text-xs text-[var(--ks-text-muted)]">
                    Quét mã VietQR bằng ứng dụng ngân hàng để chuyển khoản đúng số tiền và nội dung <b>${booking.bookingCode}</b>. (Chế độ demo đồ án: bấm nút bên dưới để xác nhận thanh toán ngay.)
                </p>
                <form method="post" action="${ctx}/payment/mock-confirm">
                    <input type="hidden" name="bookingId" value="${booking.id}">
                    <button type="submit" class="ks-btn ks-btn-peak ks-btn-lg w-full justify-center font-display uppercase tracking-wider text-base">
                        <i data-lucide="circle-check" class="w-5 h-5"></i>
                        Giả lập thanh toán thành công (<fmt:formatNumber value="${booking.totalPrice}" type="number"/>đ)
                    </button>
                </form>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="../layout/footer.jsp"/>
