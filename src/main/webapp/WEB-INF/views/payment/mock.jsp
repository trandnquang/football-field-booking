<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-lg mx-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl p-6 text-center">
    <h1 class="text-xl font-bold">Thanh toan gia lap</h1>
    <p class="text-sm text-zinc-500 mt-2">Ban MVP chua thu tien that. Quet QR mau ben duoi hoac bam nut gia lap de xac nhan lich.</p>

    <div class="my-5 flex justify-center">
        <%-- QR VietQR mau: chi de minh hoa giao dien, khong phai tai khoan that --%>
        <img src="https://img.vietqr.io/image/VCB-1234567890-compact2.png?amount=${booking.totalPrice}&addInfo=${booking.bookingCode}&accountName=SANBONG DEMO"
             alt="QR thanh toan mau" class="w-56 h-56 border border-zinc-200 rounded-2xl">
    </div>

    <div class="text-left space-y-1 text-sm border-t border-zinc-200 dark:border-zinc-800 pt-4">
        <p>Ma dat: <strong>${booking.bookingCode}</strong></p>
        <p>San: <strong><c:out value="${booking.fieldName}"/></strong></p>
        <p>Ngay gio: <strong>${booking.bookingDate} · ${booking.startTime.toString().substring(0,5)} - ${booking.endTime.toString().substring(0,5)}</strong></p>
        <p>So tien: <strong class="text-emerald-600"><fmt:formatNumber value="${booking.totalPrice}"/>d</strong></p>
        <p>Noi dung chuyen khoan: <strong>${booking.bookingCode}</strong></p>
        <p>Trang thai thanh toan: <strong>${payment.status}</strong></p>
    </div>

    <c:choose>
        <c:when test="${payment.status == 'UNPAID'}">
            <form action="${pageContext.request.contextPath}/payment/mock-confirm" method="post" class="mt-5">
                <input type="hidden" name="bookingId" value="${booking.id}">
                <button class="w-full bg-emerald-600 text-white rounded-xl py-2.5">Gia lap da thanh toan</button>
            </form>
            <p class="text-xs text-zinc-500 mt-3">Sau MVP, nut nay se duoc thay bang SePay Sandbox: nguoi dung chuyen khoan that vao tai khoan test, SePay gui IPN ve Servlet de tu xac nhan.</p>
        </c:when>
        <c:otherwise>
            <p class="mt-5 text-emerald-600 font-medium">Lich nay da thanh toan va duoc xac nhan.</p>
            <a href="${pageContext.request.contextPath}/my-bookings" class="inline-block mt-3 bg-emerald-600 text-white rounded-xl px-6 py-2">Xem lich cua toi</a>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="../layout/footer.jsp"/>
