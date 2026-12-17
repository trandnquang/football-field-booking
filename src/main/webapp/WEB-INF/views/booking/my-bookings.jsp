<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="flex flex-wrap items-end justify-between gap-3 mb-6">
    <div>
        <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Match Tickets</div>
        <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Lịch đặt của tôi</h1>
        <p class="text-sm text-[var(--ks-text-muted)]">Thanh toán, đổi lịch, hủy lịch và đánh giá sân sau khi đá xong.</p>
    </div>
    <a href="${ctx}/fields" class="ks-btn ks-btn-primary ks-btn-sm">
        <i data-lucide="plus" class="w-4 h-4"></i> Đặt thêm sân
    </a>
</div>

<c:if test="${empty lstBooking}">
    <div class="ks-card p-12 text-center space-y-3">
        <div class="w-14 h-14 mx-auto rounded-2xl bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] flex items-center justify-center text-[var(--ks-text-muted)]">
            <i data-lucide="calendar-x" class="w-7 h-7"></i>
        </div>
        <p class="font-bold text-lg">Bạn chưa có lịch đặt nào</p>
        <p class="text-sm text-[var(--ks-text-muted)]">Chọn sân và khung giờ trống để chốt trận ngay hôm nay.</p>
        <div class="pt-1">
            <a href="${ctx}/fields" class="ks-btn ks-btn-peak">Tìm sân ngay</a>
        </div>
    </div>
</c:if>

<div class="space-y-4">
    <c:forEach var="b" items="${lstBooking}">
        <c:set var="borderClass"
               value="${b.status == 'PENDING' ? 'border-l-[#EAB308]' : (b.status == 'CONFIRMED' ? 'border-l-[#16A34A]' : (b.status == 'COMPLETED' ? 'border-l-[#0284C7]' : 'border-l-[#DC2626]'))}"/>

        <article class="ks-card border-l-4 ${borderClass} overflow-hidden">
            <div class="p-5 flex flex-col gap-4">
                <%-- Top Row: Match Ticket Header --%>
                <div class="flex flex-wrap items-center justify-between gap-3 pb-3 border-b border-[var(--ks-border)]">
                    <div class="flex flex-wrap items-center gap-2.5">
                        <span class="font-display text-2xl font-extrabold tracking-wide ks-num text-[var(--ks-text)]">
                            ${b.bookingCode}
                        </span>
                        <c:choose>
                            <c:when test="${b.status == 'PENDING'}"><span class="ks-pill ks-pill-warning">Chờ thanh toán</span></c:when>
                            <c:when test="${b.status == 'CONFIRMED'}"><span class="ks-pill ks-pill-success">Đã xác nhận</span></c:when>
                            <c:when test="${b.status == 'COMPLETED'}"><span class="ks-pill ks-pill-info">Đã đá xong</span></c:when>
                            <c:when test="${b.status == 'CANCELLED'}"><span class="ks-pill ks-pill-danger">Đã hủy</span></c:when>
                        </c:choose>
                    </div>
                    <div class="text-right">
                        <span class="text-xs text-[var(--ks-text-muted)] block">Tổng thanh toán</span>
                        <span class="font-display text-2xl font-extrabold text-[#16A34A] ks-num">
                            <fmt:formatNumber value="${b.totalPrice}" type="number"/>đ
                        </span>
                    </div>
                </div>

                <%-- Match Info Grid --%>
                <div class="grid gap-3 sm:grid-cols-3 text-sm ks-num">
                    <div class="flex items-center gap-2">
                        <i data-lucide="map-pin" class="w-4 h-4 text-[#16A34A] shrink-0"></i>
                        <span class="font-semibold truncate"><c:out value="${b.fieldName}"/></span>
                    </div>
                    <div class="flex items-center gap-2">
                        <i data-lucide="calendar" class="w-4 h-4 text-[#16A34A] shrink-0"></i>
                        <span class="font-medium"><fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy"/></span>
                    </div>
                    <div class="flex items-center gap-2">
                        <i data-lucide="clock" class="w-4 h-4 text-[#F97316] shrink-0"></i>
                        <span class="font-bold">${b.startTime.toString().substring(0,5)} – ${b.endTime.toString().substring(0,5)}</span>
                    </div>
                </div>

                <c:if test="${not empty b.note}">
                    <p class="text-xs text-[var(--ks-text-muted)] bg-[var(--ks-surface-alt)] rounded-lg px-3 py-2 border border-[var(--ks-border)]">
                        <strong>Ghi chú:</strong> <c:out value="${b.note}"/>
                    </p>
                </c:if>

                <%-- Actions & Policy Hint --%>
                <div class="flex flex-wrap items-center justify-between gap-3 pt-1">
                    <div class="flex flex-wrap items-center gap-2">
                        <c:if test="${b.status == 'PENDING'}">
                            <a href="${ctx}/payment?bookingId=${b.id}" class="ks-btn ks-btn-peak ks-btn-sm">
                                <i data-lucide="wallet" class="w-4 h-4"></i> Thanh toán ngay
                            </a>
                        </c:if>

                        <c:if test="${b.status == 'PENDING' || b.status == 'CONFIRMED'}">
                            <c:choose>
                                <c:when test="${canRescheduleMap[b.id]}">
                                    <a href="${ctx}/booking/reschedule?bookingId=${b.id}" class="ks-btn ks-btn-outline ks-btn-sm">
                                        <i data-lucide="calendar-sync" class="w-4 h-4"></i> Đổi lịch
                                    </a>
                                </c:when>
                                <c:otherwise>
                                    <span class="ks-btn ks-btn-outline ks-btn-sm ks-btn-disabled" title="Chỉ đổi được khi còn trên 6 tiếng trước giờ đá">
                                        <i data-lucide="calendar-sync" class="w-4 h-4"></i> Đổi lịch (&le;6h)
                                    </span>
                                </c:otherwise>
                            </c:choose>

                            <button type="button" class="ks-btn ks-btn-danger-outline ks-btn-sm"
                                    onclick="document.getElementById('cancel-${b.id}').showModal()">
                                <i data-lucide="x-circle" class="w-4 h-4"></i> Hủy lịch
                            </button>

                            <dialog id="cancel-${b.id}" class="ks-modal">
                                <div class="p-6 space-y-4">
                                    <div class="flex items-center justify-between">
                                        <h3 class="font-display text-2xl font-extrabold uppercase">Xác nhận hủy lịch ${b.bookingCode}</h3>
                                        <button type="button" onclick="this.closest('dialog').close()" class="p-1 rounded-lg hover:bg-[var(--ks-surface-muted)]">
                                            <i data-lucide="x" class="w-4 h-4"></i>
                                        </button>
                                    </div>
                                    <p class="text-sm text-[var(--ks-text-secondary)] ks-num">
                                        <b><c:out value="${b.fieldName}"/></b> ·
                                        <fmt:formatDate value="${b.bookingDate}" pattern="dd/MM/yyyy"/> ·
                                        ${b.startTime.toString().substring(0,5)}–${b.endTime.toString().substring(0,5)}
                                    </p>
                                    <div class="rounded-xl p-3.5 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] text-sm space-y-1.5 ks-num">
                                        <div class="flex justify-between">
                                            <span class="text-[var(--ks-text-muted)]">Mức hoàn theo chính sách (12h / 6h):</span>
                                            <b>${refundPercentMap[b.id]}%</b>
                                        </div>
                                        <div class="flex justify-between">
                                            <span class="text-[var(--ks-text-muted)]">Số tiền cọc được hoàn lại:</span>
                                            <b class="text-[#16A34A] text-base">
                                                <fmt:formatNumber value="${refundAmountMap[b.id]}" type="number"/>đ
                                            </b>
                                        </div>
                                        <p class="text-xs text-[var(--ks-text-muted)] pt-1 border-t border-[var(--ks-border)]">
                                            Hủy trước &ge;12h hoàn 100% · 6–12h hoàn 50% · dưới 6h không hoàn. (Lịch chưa thanh toán hoàn 0đ.)
                                        </p>
                                    </div>
                                    <form method="post" action="${ctx}/booking/cancel" class="flex justify-end gap-2 pt-2">
                                        <input type="hidden" name="bookingId" value="${b.id}">
                                        <button type="button" class="ks-btn ks-btn-outline" onclick="this.closest('dialog').close()">Giữ lại lịch</button>
                                        <button type="submit" class="ks-btn ks-btn-danger">Xác nhận hủy</button>
                                    </form>
                                </div>
                            </dialog>
                        </c:if>

                        <c:if test="${b.status == 'COMPLETED' && reviewedMap[b.id] == false}">
                            <button type="button" class="ks-btn ks-btn-peak ks-btn-sm"
                                    onclick="document.getElementById('review-${b.id}').showModal()">
                                <i data-lucide="star" class="w-4 h-4"></i> Đánh giá sân
                            </button>
                            <dialog id="review-${b.id}" class="ks-modal">
                                <div class="p-6 space-y-4">
                                    <div class="flex items-center justify-between">
                                        <h3 class="font-display text-2xl font-extrabold uppercase">Đánh giá <c:out value="${b.fieldName}"/></h3>
                                        <button type="button" onclick="this.closest('dialog').close()" class="p-1 rounded-lg hover:bg-[var(--ks-surface-muted)]">
                                            <i data-lucide="x" class="w-4 h-4"></i>
                                        </button>
                                    </div>
                                    <form method="post" action="${ctx}/review/create" class="space-y-4">
                                        <input type="hidden" name="bookingId" value="${b.id}">
                                        <input type="hidden" name="back" value="/my-bookings">
                                        <div class="flex flex-wrap gap-2">
                                            <c:forEach begin="1" end="5" var="star">
                                                <label class="cursor-pointer inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-[var(--ks-border)] bg-[var(--ks-surface-alt)] text-xs font-bold">
                                                    <input type="radio" name="rating" value="${star}" ${star == 5 ? 'checked' : ''} class="accent-[#F97316]">
                                                    <span>${star} ★</span>
                                                </label>
                                            </c:forEach>
                                        </div>
                                        <textarea name="comment" rows="3" maxlength="500" class="ks-textarea w-full"
                                                  placeholder="Mặt cỏ, đèn, bãi xe, thái độ chủ sân..."></textarea>
                                        <div class="flex justify-end gap-2">
                                            <button type="button" class="ks-btn ks-btn-outline" onclick="this.closest('dialog').close()">Để sau</button>
                                            <button type="submit" class="ks-btn ks-btn-primary">Gửi đánh giá</button>
                                        </div>
                                    </form>
                                </div>
                            </dialog>
                        </c:if>

                        <c:if test="${b.status == 'COMPLETED' && reviewedMap[b.id] == true}">
                            <span class="ks-pill ks-pill-neutral">
                                <i data-lucide="star" class="w-3.5 h-3.5 text-[#F97316] fill-current"></i> Đã đánh giá
                            </span>
                        </c:if>
                    </div>

                    <c:if test="${b.status == 'PENDING' || b.status == 'CONFIRMED'}">
                        <span class="text-[11px] text-[var(--ks-text-muted)] ks-num">
                            Hoàn 100% trước 12h · Đổi lịch &gt; 6h
                        </span>
                    </c:if>
                </div>
            </div>
        </article>
    </c:forEach>
</div>

<jsp:include page="../layout/footer.jsp"/>
