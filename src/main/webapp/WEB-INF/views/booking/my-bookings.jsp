<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-3xl font-extrabold mb-1">Lịch của tôi</h1>
<p class="opacity-70 mb-6">Thanh toán, đổi lịch, hủy lịch và đánh giá sân sau khi đá xong.</p>

<c:if test="${empty lstBooking}">
    <div class="card bg-base-100 shadow-sm">
        <div class="card-body items-center text-center py-12">
            <i data-lucide="calendar-x" class="w-12 h-12 opacity-40"></i>
            <p class="font-semibold">Bạn chưa có lịch đặt nào</p>
            <a href="${pageContext.request.contextPath}/fields" class="btn btn-primary">Tìm sân ngay</a>
        </div>
    </div>
</c:if>

<div class="space-y-4">
    <c:forEach var="b" items="${lstBooking}">
        <article class="card bg-base-100 shadow-sm">
            <div class="card-body gap-3">
                <div class="flex flex-wrap items-center gap-2">
                    <span class="font-mono font-bold">${b.bookingCode}</span>
                    <c:choose>
                        <c:when test="${b.status == 'PENDING'}"><span class="badge badge-warning">Chờ thanh toán</span></c:when>
                        <c:when test="${b.status == 'CONFIRMED'}"><span class="badge badge-success">Đã xác nhận</span></c:when>
                        <c:when test="${b.status == 'COMPLETED'}"><span class="badge badge-info">Đã đá xong</span></c:when>
                        <c:when test="${b.status == 'CANCELLED'}"><span class="badge badge-error">Đã hủy</span></c:when>
                    </c:choose>
                    <span class="ml-auto font-bold text-primary"><fmt:formatNumber value="${b.totalPrice}" type="number"/>đ</span>
                </div>
                <div class="grid gap-1 text-sm sm:grid-cols-3">
                    <span class="flex items-center gap-1"><i data-lucide="volleyball" class="w-4 h-4"></i> <c:out value="${b.fieldName}"/></span>
                    <span class="flex items-center gap-1"><i data-lucide="calendar" class="w-4 h-4"></i> <fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy"/></span>
                    <span class="flex items-center gap-1"><i data-lucide="clock" class="w-4 h-4"></i> ${b.startTime.toString().substring(0,5)}–${b.endTime.toString().substring(0,5)}</span>
                </div>
                <c:if test="${not empty b.note}">
                    <p class="text-sm opacity-70">Ghi chú: <c:out value="${b.note}"/></p>
                </c:if>

                <div class="flex flex-wrap gap-2 mt-1">
                    <c:if test="${b.status == 'PENDING'}">
                        <a href="${pageContext.request.contextPath}/payment?bookingId=${b.id}" class="btn btn-primary btn-sm">
                            <i data-lucide="wallet" class="w-4 h-4"></i> Thanh toán
                        </a>
                    </c:if>
                    <c:if test="${b.status == 'PENDING' || b.status == 'CONFIRMED'}">
                        <c:choose>
                            <c:when test="${canRescheduleMap[b.id]}">
                                <a href="${pageContext.request.contextPath}/booking/reschedule?bookingId=${b.id}" class="btn btn-outline btn-sm">
                                    <i data-lucide="calendar-sync" class="w-4 h-4"></i> Đổi lịch
                                </a>
                            </c:when>
                            <c:otherwise>
                                <span class="btn btn-outline btn-sm btn-disabled" title="Chỉ đổi được khi còn trên 6 tiếng trước giờ đá">
                                    <i data-lucide="calendar-sync" class="w-4 h-4"></i> Đổi lịch (&le;6h)
                                </span>
                            </c:otherwise>
                        </c:choose>

                        <button type="button" class="btn btn-outline btn-error btn-sm"
                                onclick="document.getElementById('cancel-${b.id}').showModal()">
                            <i data-lucide="x-circle" class="w-4 h-4"></i> Hủy lịch
                        </button>
                        <dialog id="cancel-${b.id}" class="modal">
                            <div class="modal-box">
                                <h3 class="font-bold text-lg mb-2">Xác nhận hủy lịch ${b.bookingCode}</h3>
                                <p class="text-sm opacity-80 mb-3">
                                    <b><c:out value="${b.fieldName}"/></b> ·
                                    <fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy"/> ·
                                    ${b.startTime.toString().substring(0,5)}–${b.endTime.toString().substring(0,5)}
                                </p>
                                <div class="bg-base-200 rounded-box p-3 text-sm space-y-1 mb-4">
                                    <div class="flex justify-between">
                                        <span>Mức hoàn theo chính sách (12h / 6h):</span>
                                        <b>${refundPercentMap[b.id]}%</b>
                                    </div>
                                    <div class="flex justify-between">
                                        <span>Số tiền cọc được hoàn lại:</span>
                                        <b class="text-primary text-base">
                                            <fmt:formatNumber value="${refundAmountMap[b.id]}" type="number"/>đ
                                        </b>
                                    </div>
                                    <p class="text-xs opacity-70 pt-1">
                                        Hủy trước &ge;12h hoàn 100% · 6–12h hoàn 50% · dưới 6h không hoàn. (Lịch chưa thanh toán hoàn 0đ.)
                                    </p>
                                </div>
                                <form method="post" action="${pageContext.request.contextPath}/booking/cancel" class="modal-action">
                                    <input type="hidden" name="bookingId" value="${b.id}">
                                    <button type="button" class="btn btn-ghost" onclick="this.closest('dialog').close()">Giữ lại lịch</button>
                                    <button type="submit" class="btn btn-error">Xác nhận hủy</button>
                                </form>
                            </div>
                            <form method="dialog" class="modal-backdrop"><button>Đóng</button></form>
                        </dialog>
                    </c:if>
                    <c:if test="${b.status == 'COMPLETED' && reviewedMap[b.id] == false}">
                        <button class="btn btn-accent text-accent-content btn-sm"
                                onclick="document.getElementById('review-${b.id}').showModal()">
                            <i data-lucide="star" class="w-4 h-4"></i> Đánh giá sân
                        </button>
                        <dialog id="review-${b.id}" class="modal">
                            <div class="modal-box">
                                <h3 class="font-bold text-lg mb-3">Đánh giá <c:out value="${b.fieldName}"/></h3>
                                <form method="post" action="${pageContext.request.contextPath}/review/create" class="space-y-3">
                                    <input type="hidden" name="bookingId" value="${b.id}">
                                    <input type="hidden" name="back" value="/my-bookings">
                                    <div class="rating rating-lg">
                                        <c:forEach begin="1" end="5" var="star">
                                            <input type="radio" name="rating" value="${star}" class="mask mask-star-2 bg-accent" ${star == 5 ? 'checked' : ''} aria-label="${star} sao">
                                        </c:forEach>
                                    </div>
                                    <textarea name="comment" rows="3" maxlength="500" class="textarea textarea-bordered w-full"
                                              placeholder="Mặt cỏ, đèn, bãi xe, thái độ chủ sân..."></textarea>
                                    <div class="modal-action">
                                        <button type="button" class="btn btn-ghost" onclick="this.closest('dialog').close()">Để sau</button>
                                        <button type="submit" class="btn btn-primary">Gửi đánh giá</button>
                                    </div>
                                </form>
                            </div>
                            <form method="dialog" class="modal-backdrop"><button>Đóng</button></form>
                        </dialog>
                    </c:if>
                    <c:if test="${b.status == 'COMPLETED' && reviewedMap[b.id] == true}">
                        <span class="badge badge-ghost py-3"><i data-lucide="star" class="w-3 h-3"></i> Đã đánh giá</span>
                    </c:if>
                </div>
            </div>
        </article>
    </c:forEach>
</div>

<jsp:include page="../layout/footer.jsp"/>
