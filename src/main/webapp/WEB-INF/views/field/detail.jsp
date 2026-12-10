<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<a href="${pageContext.request.contextPath}/fields" class="link link-hover text-sm flex items-center gap-1 mb-4">
    <i data-lucide="arrow-left" class="w-4 h-4"></i> Quay lại danh sách sân
</a>

<div class="grid gap-6 lg:grid-cols-[1fr_380px] items-start">
    <div class="space-y-6">
        <%-- Ảnh + thông tin sân --%>
        <article class="card bg-base-100 shadow-sm overflow-hidden">
            <figure>
                <img src="${empty field.imageUrl ? pageContext.request.contextPath.concat('/assets/img/field-placeholder.svg') : field.imageUrl}"
                     data-fallback="${pageContext.request.contextPath}/assets/img/field-placeholder.svg"
                     onerror="imgFallback(this)" class="field-img" alt="${field.name}">
            </figure>
            <div class="card-body gap-3">
                <div class="flex flex-wrap items-start justify-between gap-2">
                    <h1 class="text-2xl font-extrabold leading-tight"><c:out value="${field.name}"/></h1>
                    <span class="badge badge-primary badge-lg">Sân ${field.size} người</span>
                </div>
                <p class="opacity-70 flex items-center gap-1">
                    <i data-lucide="map-pin" class="w-4 h-4"></i>
                    <c:out value="${field.address}"/>, <c:out value="${field.district}"/>, <c:out value="${field.city}"/>
                </p>
                <div class="flex flex-wrap gap-4 text-sm">
                    <span class="flex items-center gap-1"><i data-lucide="layers" class="w-4 h-4"></i> <c:out value="${field.surface}"/></span>
                    <span class="flex items-center gap-1"><i data-lucide="user-round" class="w-4 h-4"></i> Chủ sân: <c:out value="${field.ownerName}"/></span>
                    <span class="flex items-center gap-1"><i data-lucide="clock" class="w-4 h-4"></i> 05:00–23:00</span>
                </div>
                <p class="whitespace-pre-line"><c:out value="${field.description}"/></p>
                <div class="stats stats-horizontal bg-base-200 w-full">
                    <div class="stat">
                        <div class="stat-title">Giá thường</div>
                        <div class="stat-value text-lg text-primary"><fmt:formatNumber value="${field.priceNormal}" type="number"/>đ</div>
                        <div class="stat-desc">mỗi giờ</div>
                    </div>
                    <div class="stat">
                        <div class="stat-title">Giờ vàng 17:00–21:00</div>
                        <div class="stat-value text-lg text-accent"><fmt:formatNumber value="${field.pricePeak}" type="number"/>đ</div>
                        <div class="stat-desc">mỗi giờ</div>
                    </div>
                    <div class="stat">
                        <div class="stat-title">Đánh giá</div>
                        <div class="stat-value text-lg">
                            <c:choose>
                                <c:when test="${field.reviewCount > 0}">★ <fmt:formatNumber value="${field.avgRating}" maxFractionDigits="1"/></c:when>
                                <c:otherwise>—</c:otherwise>
                            </c:choose>
                        </div>
                        <div class="stat-desc">${field.reviewCount} lượt đánh giá</div>
                    </div>
                </div>
                <c:if test="${not empty lstService}">
                    <div>
                        <h3 class="font-semibold mb-2">Dịch vụ đi kèm</h3>
                        <div class="flex flex-wrap gap-2">
                            <c:forEach var="s" items="${lstService}">
                                <span class="badge badge-outline py-3">
                                    <c:out value="${s.name}"/> · <fmt:formatNumber value="${s.price}" type="number"/>đ
                                </span>
                            </c:forEach>
                        </div>
                    </div>
                </c:if>
            </div>
        </article>

        <%-- Đánh giá công khai --%>
        <section class="card bg-base-100 shadow-sm" id="reviews">
            <div class="card-body gap-4">
                <h2 class="text-xl font-bold flex items-center gap-2">
                    <i data-lucide="message-square-heart" class="w-5 h-5 text-primary"></i>
                    Đánh giá từ người đã đá
                    <c:if test="${field.reviewCount > 0}">
                        <span class="badge badge-accent">★ <fmt:formatNumber value="${field.avgRating}" maxFractionDigits="1"/> · ${field.reviewCount} lượt</span>
                    </c:if>
                </h2>

                <%-- Bộ lọc đánh giá theo số sao 1..5 --%>
                <div class="flex flex-wrap gap-1.5">
                    <a href="${pageContext.request.contextPath}/fields/detail?id=${field.id}&date=${date}#reviews"
                       class="btn btn-xs ${empty selectedRating ? 'btn-primary' : 'btn-outline'}">Tất cả</a>
                    <c:forEach begin="1" end="5" var="s">
                        <c:set var="starVal" value="${6 - s}"/>
                        <a href="${pageContext.request.contextPath}/fields/detail?id=${field.id}&date=${date}&rating=${starVal}#reviews"
                           class="btn btn-xs ${selectedRating == starVal ? 'btn-accent text-accent-content' : 'btn-outline'}">
                            ${starVal} ★
                        </a>
                    </c:forEach>
                </div>

                <c:if test="${not empty reviewableBooking}">
                    <form method="post" action="${pageContext.request.contextPath}/review/create"
                          class="bg-base-200 rounded-box p-4 space-y-3">
                        <p class="font-semibold text-sm">Bạn đã đá tại sân này (lịch ${reviewableBooking.bookingCode}). Chia sẻ cảm nhận nhé!</p>
                        <input type="hidden" name="bookingId" value="${reviewableBooking.id}">
                        <input type="hidden" name="back" value="/fields/detail?id=${field.id}#reviews">
                        <div class="rating rating-lg">
                            <c:forEach begin="1" end="5" var="star">
                                <input type="radio" name="rating" value="${star}" class="mask mask-star-2 bg-accent" ${star == 5 ? 'checked' : ''} aria-label="${star} sao">
                            </c:forEach>
                        </div>
                        <textarea name="comment" rows="3" maxlength="500" class="textarea textarea-bordered w-full"
                                  placeholder="Mặt cỏ, đèn, bãi xe, thái độ chủ sân..."></textarea>
                        <button type="submit" class="btn btn-primary btn-sm">Gửi đánh giá</button>
                    </form>
                </c:if>

                <c:if test="${empty lstReview}">
                    <p class="opacity-70 text-sm">
                        ${empty selectedRating ? 'Chưa có đánh giá nào. Đội nào đá xong nhớ quay lại đánh giá để giúp đội khác nhé.' : 'Chưa có đánh giá nào ở mức sao này.'}
                    </p>
                </c:if>
                <div class="space-y-4">
                    <c:forEach var="r" items="${lstReview}">
                        <article class="border-b border-base-300 pb-4 last:border-0">
                            <div class="flex items-center gap-3">
                                <span class="avatar placeholder">
                                    <span class="bg-primary text-primary-content w-10 rounded-full">
                                        <span class="font-bold">${r.userName.substring(0,1)}</span>
                                    </span>
                                </span>
                                <div>
                                    <div class="font-semibold flex flex-wrap items-center gap-2">
                                        <c:out value="${r.userName}"/>
                                        <span class="badge badge-success badge-sm">Đã đặt sân thực tế</span>
                                    </div>
                                    <div class="text-xs opacity-60">
                                        <fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy HH:mm"/>
                                    </div>
                                </div>
                                <span class="ml-auto text-accent font-bold">★ ${r.rating}</span>
                            </div>
                            <p class="mt-2 whitespace-pre-line"><c:out value="${r.comment}"/></p>

                            <div class="mt-2 flex items-center gap-2" x-data="{ liked: false, count: 0 }">
                                <button type="button"
                                        @click="liked = !liked; count = liked ? count + 1 : count - 1"
                                        :class="liked ? 'btn btn-xs btn-primary' : 'btn btn-xs btn-ghost border border-base-300'">
                                    <i data-lucide="thumbs-up" class="w-3.5 h-3.5"></i>
                                    <span>Hữu ích</span>
                                    <span x-show="count > 0" x-text="'(' + count + ')'"></span>
                                </button>
                            </div>

                            <c:choose>
                                <c:when test="${not empty r.ownerReply}">
                                    <div class="mt-2 ml-6 bg-base-200 rounded-box p-3 text-sm">
                                        <span class="font-semibold text-primary">Chủ sân phản hồi:</span>
                                        <p class="whitespace-pre-line mt-1"><c:out value="${r.ownerReply}"/></p>
                                    </div>
                                </c:when>
                                <c:when test="${not empty sessionScope.currentUser && (sessionScope.currentUser.id == field.ownerId || sessionScope.currentUser.role == 'ADMIN')}">
                                    <form method="post" action="${pageContext.request.contextPath}/owner/reviews" class="mt-2 ml-6 flex gap-2">
                                        <input type="hidden" name="reviewId" value="${r.id}">
                                        <input type="hidden" name="back" value="/fields/detail?id=${field.id}#reviews">
                                        <input type="text" name="reply" maxlength="300" required
                                               placeholder="Phản hồi đánh giá của khách..."
                                               class="input input-bordered input-sm flex-1">
                                        <button type="submit" class="btn btn-primary btn-sm">Gửi phản hồi</button>
                                    </form>
                                </c:when>
                            </c:choose>
                        </article>
                    </c:forEach>
                </div>
            </div>
        </section>
    </div>

    <%-- Khung chọn lịch trống theo thời gian thực bên phải (Alpine.js + /api/availability) --%>
    <aside class="card bg-base-100 border border-base-300 shadow-sm lg:sticky lg:top-24"
           x-data="detailSlotWidget(${field.id}, '${date}', '${today}', ${field.priceNormal}, ${field.pricePeak}, '${pageContext.request.contextPath}')">
        <div class="card-body gap-4">
            <h2 class="text-lg font-bold flex items-center gap-2">
                <i data-lucide="calendar-clock" class="w-5 h-5 text-primary"></i> Lịch trống theo ngày
            </h2>
            <div class="flex gap-2 items-center">
                <input type="date" x-model="date" :min="today" @change="loadSlots()"
                       class="input input-bordered flex-1" aria-label="Chọn ngày xem lịch">
            </div>

            <div class="flex flex-wrap gap-2 text-xs">
                <span class="flex items-center gap-1"><span class="inline-block w-3 h-3 rounded bg-primary/15 border border-primary/40"></span> Giờ thường</span>
                <span class="flex items-center gap-1"><span class="inline-block w-3 h-3 rounded bg-accent/15 border border-accent"></span> Giờ vàng</span>
                <span class="flex items-center gap-1"><span class="inline-block w-3 h-3 rounded bg-base-300"></span> Đã đặt</span>
                <span class="flex items-center gap-1"><span class="inline-block w-3 h-3 rounded bg-primary"></span> Đang chọn</span>
            </div>

            <div class="slot-grid" style="grid-template-columns: repeat(auto-fill, minmax(60px, 1fr));">
                <template x-for="slot in slots" :key="slot.min">
                    <button type="button"
                            @click="pick(slot)"
                            :disabled="slot.booked || slot.past"
                            :class="{
                                'slot-cell': true,
                                'slot-peak': slot.peak && !slot.booked && !slot.past,
                                'slot-booked': slot.booked,
                                'slot-past': slot.past && !slot.booked,
                                'slot-selected': isSelectedEdge(slot.min),
                                'slot-in-range': isInRange(slot.min)
                            }"
                            x-text="slot.label"></button>
                </template>
            </div>

            <p class="text-xs font-medium min-h-4" x-text="summaryText"></p>

            <div class="divider my-0"></div>
            <ul class="text-sm space-y-1 opacity-80">
                <li class="flex gap-2"><i data-lucide="check" class="w-4 h-4 text-primary shrink-0"></i> Đặt theo ô 30 phút, tối thiểu 60 phút</li>
                <li class="flex gap-2"><i data-lucide="check" class="w-4 h-4 text-primary shrink-0"></i> Hủy trước 12h hoàn 100%, 6–12h hoàn 50%</li>
                <li class="flex gap-2"><i data-lucide="check" class="w-4 h-4 text-primary shrink-0"></i> Đặt cố định theo tuần tới 8 buổi</li>
            </ul>

            <a :href="bookingUrl()" class="btn btn-primary btn-lg w-full">
                <i data-lucide="calendar-plus" class="w-5 h-5"></i>
                <span x-text="selStart !== null && selEnd !== null ? 'Đặt khung giờ này' : 'Đặt sân ngay'"></span>
            </a>
            <p class="text-xs text-center opacity-60">Hoặc hỏi trợ lý Kèo Sân ở góc phải để được tư vấn nhanh.</p>
        </div>
    </aside>
</div>

<script>
    function detailSlotWidget(fieldId, initDate, today, priceNormal, pricePeak, ctx) {
        return {
            date: initDate || today,
            today: today,
            booked: [],
            slots: [],
            selStart: null,
            selEnd: null,
            init() {
                this.loadSlots();
            },
            toHHMM(min) {
                var h = Math.floor(min / 60), m = min % 60;
                return (h < 10 ? '0' : '') + h + ':' + (m < 10 ? '0' : '') + m;
            },
            toMin(hhmm) {
                var p = hhmm.split(':');
                return parseInt(p[0], 10) * 60 + parseInt(p[1], 10);
            },
            async loadSlots() {
                this.selStart = null;
                this.selEnd = null;
                try {
                    var res = await fetch(ctx + '/api/availability?fieldId=' + fieldId + '&date=' + this.date);
                    var data = await res.json();
                    this.booked = data.map(s => ({ startMin: this.toMin(s.start), endMin: this.toMin(s.end) }));
                } catch (e) {
                    this.booked = [];
                }
                this.buildSlots();
            },
            buildSlots() {
                var now = new Date();
                var todayStr = now.getFullYear() + '-' + String(now.getMonth() + 1).padStart(2, '0') + '-' + String(now.getDate()).padStart(2, '0');
                var nowMin = now.getHours() * 60 + now.getMinutes();
                var list = [];
                for (var min = 5 * 60; min < 23 * 60; min += 30) {
                    var h = Math.floor(min / 60);
                    var isBooked = this.booked.some(b => min >= b.startMin && min < b.endMin);
                    var isPast = (this.date === todayStr) && (min <= nowMin);
                    list.push({
                        min: min,
                        label: this.toHHMM(min),
                        peak: h >= 17 && h < 21,
                        booked: isBooked,
                        past: isPast
                    });
                }
                this.slots = list;
            },
            pick(slot) {
                if (slot.booked || slot.past) return;
                if (this.selStart === null || (this.selStart !== null && this.selEnd !== null)) {
                    this.selStart = slot.min;
                    this.selEnd = null;
                } else if (slot.min > this.selStart) {
                    for (var m = this.selStart; m <= slot.min; m += 30) {
                        if (this.booked.some(b => m >= b.startMin && m < b.endMin)) {
                            alert('Khoảng giờ chọn có khung đã đặt. Vui lòng chọn lại.');
                            this.selStart = null;
                            return;
                        }
                    }
                    this.selEnd = slot.min + 30;
                } else {
                    this.selStart = slot.min;
                    this.selEnd = null;
                }
            },
            isSelectedEdge(min) {
                return (this.selStart !== null && min === this.selStart) || (this.selEnd !== null && min === this.selEnd - 30);
            },
            isInRange(min) {
                return this.selStart !== null && this.selEnd !== null && min > this.selStart && min < this.selEnd;
            },
            get summaryText() {
                if (this.selStart !== null && this.selEnd !== null) {
                    var total = calcPrice(this.toHHMM(this.selStart), this.toHHMM(this.selEnd), priceNormal, pricePeak);
                    return 'Đã chọn ' + this.toHHMM(this.selStart) + ' – ' + this.toHHMM(this.selEnd) + ' · Tạm tính: ' + formatVND(total);
                }
                if (this.selStart !== null) {
                    return 'Bắt đầu ' + this.toHHMM(this.selStart) + ' — bấm ô tiếp theo để chọn giờ kết thúc.';
                }
                return 'Bấm vào ô giờ để chọn nhanh khung giờ muốn đặt.';
            },
            bookingUrl() {
                var url = ctx + '/booking/create?fieldId=' + fieldId + '&date=' + this.date;
                if (this.selStart !== null && this.selEnd !== null) {
                    url += '&startTime=' + this.toHHMM(this.selStart) + '&endTime=' + this.toHHMM(this.selEnd);
                }
                return url;
            }
        };
    }
</script>

<%-- Thanh đặt sân cố định dưới màn hình điện thoại --%>
<div class="fixed bottom-0 inset-x-0 z-30 bg-base-100 border-t border-base-300 p-3 flex items-center gap-3 lg:hidden">
    <div class="flex-1">
        <div class="font-bold text-primary"><fmt:formatNumber value="${field.priceNormal}" type="number"/>đ<span class="text-sm font-normal opacity-60">/giờ</span></div>
        <div class="text-xs text-accent">Giờ vàng <fmt:formatNumber value="${field.pricePeak}" type="number"/>đ</div>
    </div>
    <a href="${pageContext.request.contextPath}/booking/create?fieldId=${field.id}&date=${date}" class="btn btn-primary">Đặt sân</a>
</div>
<div class="h-20 lg:hidden"></div>

<jsp:include page="../layout/footer.jsp"/>
