<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-2xl mx-auto">
    <h1 class="text-3xl font-extrabold mb-6">Thanh toán lịch ${booking.bookingCode}</h1>

    <div class="card bg-base-100 shadow-sm mb-6">
        <div class="card-body gap-2">
            <div class="flex justify-between"><span class="opacity-70">Sân</span><b><c:out value="${booking.fieldName}"/></b></div>
            <div class="flex justify-between"><span class="opacity-70">Ngày đá</span><b><fmt:formatDate value="${booking.bookingDate}" pattern="dd/MM/yyyy"/></b></div>
            <div class="flex justify-between"><span class="opacity-70">Giờ đá</span><b>${booking.startTime.toString().substring(0,5)}–${booking.endTime.toString().substring(0,5)}</b></div>
            <c:forEach var="s" items="${lstService}">
                <div class="flex justify-between text-sm"><span class="opacity-70">+ <c:out value="${s.serviceName}"/></span><span><fmt:formatNumber value="${s.priceSnapshot}" type="number"/>đ</span></div>
            </c:forEach>
            <div class="divider my-1"></div>
            <div class="flex justify-between text-lg"><span>Tổng thanh toán</span><b class="text-primary"><fmt:formatNumber value="${booking.totalPrice}" type="number"/>đ</b></div>
            <div class="flex justify-between text-sm"><span class="opacity-70">Trạng thái</span>
                <c:choose>
                    <c:when test="${payment.status == 'PAID'}"><span class="badge badge-success">Đã thanh toán</span></c:when>
                    <c:otherwise><span class="badge badge-warning">Chưa thanh toán</span></c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>

    <c:choose>
        <c:when test="${payment.status == 'PAID'}">
            <div class="alert alert-success">
                <i data-lucide="circle-check" class="w-5 h-5"></i>
                <span>Lịch đã thanh toán và được xác nhận. Hẹn gặp đội bạn tại sân!</span>
            </div>
            <a href="${pageContext.request.contextPath}/my-bookings" class="btn btn-primary mt-4">Về lịch của tôi</a>
        </c:when>
        <c:when test="${not empty sepayMerchantId}">
            <%-- Thanh toán thật qua SePay Sandbox: chuyển khoản VietQR với nội dung chứa mã lịch --%>
            <div class="card bg-base-100 shadow-sm">
                <div class="card-body gap-3">
                    <h2 class="font-bold flex items-center gap-2"><i data-lucide="qr-code" class="w-5 h-5"></i> Thanh toán qua SePay (VietQR)</h2>
                    <p class="text-sm opacity-80">
                        Quét mã QR bằng app ngân hàng hoặc chuyển khoản với nội dung
                        <b class="font-mono">${booking.bookingCode}</b> để hệ thống tự xác nhận.
                        Số tiền: <b><fmt:formatNumber value="${booking.totalPrice}" type="number"/>đ</b>.
                    </p>
                    <img class="mx-auto w-64 rounded-xl border border-base-300"
                         src="https://qr.sepay.vn/img?acc=${sepayMerchantId}&bank=MBBank&amount=${booking.totalPrice}&des=${booking.bookingCode}"
                         alt="Mã QR thanh toán SePay" loading="lazy">
                    <p class="text-xs opacity-60 text-center">
                        Sau khi chuyển khoản, SePay sẽ gửi thông báo về Kèo Sân và lịch tự chuyển sang "Đã xác nhận".
                        Bạn có thể tải lại trang này sau ít giây.
                    </p>
                    <a href="${pageContext.request.contextPath}/payment?bookingId=${booking.id}" class="btn btn-outline">
                        <i data-lucide="refresh-cw" class="w-4 h-4"></i> Kiểm tra trạng thái
                    </a>
                </div>
            </div>
        </c:when>
        <c:otherwise>
            <%-- Hiển thị mã QR VietQR + giữ nút giả lập thanh toán thành công cho demo bảo vệ đồ án --%>
            <div class="card bg-base-100 border border-base-300 shadow-sm">
                <div class="card-body gap-4">
                    <h2 class="font-bold flex items-center gap-2">
                        <i data-lucide="qr-code" class="w-5 h-5 text-primary"></i> Chuyển khoản VietQR
                    </h2>
                    <div class="grid gap-4 sm:grid-cols-[200px_1fr] items-center bg-base-200 rounded-box p-4">
                        <img class="w-48 mx-auto rounded-box border border-base-300 bg-white"
                             src="https://img.vietqr.io/image/MB-0901234567-compact2.png?amount=${booking.totalPrice}&addInfo=${booking.bookingCode}&accountName=KEO%20SAN"
                             alt="Mã QR VietQR thanh toán ${booking.bookingCode}" loading="lazy">
                        <div class="text-sm space-y-1.5">
                            <div class="flex justify-between gap-2"><span class="opacity-70">Ngân hàng</span><b>MB Bank (Quân Đội)</b></div>
                            <div class="flex justify-between gap-2"><span class="opacity-70">Số tài khoản</span><b class="font-mono">0901234567</b></div>
                            <div class="flex justify-between gap-2"><span class="opacity-70">Chủ tài khoản</span><b>KEO SAN</b></div>
                            <div class="flex justify-between gap-2"><span class="opacity-70">Số tiền</span><b class="text-primary"><fmt:formatNumber value="${booking.totalPrice}" type="number"/>đ</b></div>
                            <div class="flex justify-between gap-2"><span class="opacity-70">Nội dung CK</span><b class="font-mono text-accent">${booking.bookingCode}</b></div>
                        </div>
                    </div>
                    <p class="text-xs opacity-70">
                        Quét mã VietQR bằng ứng dụng ngân hàng để chuyển khoản đúng số tiền và nội dung <b>${booking.bookingCode}</b>.
                        (Chế độ demo đồ án: bấm nút bên dưới để xác nhận thanh toán ngay.)
                    </p>
                    <form method="post" action="${pageContext.request.contextPath}/payment/mock-confirm">
                        <input type="hidden" name="bookingId" value="${booking.id}">
                        <button type="submit" class="btn btn-primary btn-lg w-full">
                            <i data-lucide="circle-check" class="w-5 h-5"></i> Giả lập thanh toán thành công (<fmt:formatNumber value="${booking.totalPrice}" type="number"/>đ)
                        </button>
                    </form>
                </div>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="../layout/footer.jsp"/>
