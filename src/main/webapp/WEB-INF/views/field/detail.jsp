<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="fallbackIdx" value="${(field.id % 6) + 1}"/>
<c:set var="fallbackImg" value="${ctx}/assets/img/fields/pitch-${fallbackIdx}.jpg"/>

<%-- Breadcrumb --%>
<div class="flex flex-wrap items-center justify-between gap-3 mb-5">
    <a href="${ctx}/fields" class="inline-flex items-center gap-1.5 text-sm font-semibold text-[var(--ks-text-muted)] hover:text-[#16A34A] transition-colors">
        <i data-lucide="arrow-left" class="w-4 h-4"></i> Quay lại danh sách sân
    </a>
    <div class="text-xs text-[var(--ks-text-muted)] ks-num">
        Mã sân: <strong class="text-[var(--ks-text)]">#${field.id}</strong> · Mở cửa <strong>05:00–23:00</strong>
    </div>
</div>

<%-- HERO BANNER THÔNG SỐ SÂN --%>
<section class="relative overflow-hidden rounded-2xl bg-[#0B1220] text-white border border-white/10 shadow-xl mb-6">
    <div class="grid lg:grid-cols-[1.15fr_1fr]">
        <div class="relative min-h-[240px] sm:min-h-[300px] bg-[#0B1220]">
            <img src="${empty field.imageUrl ? fallbackImg : field.imageUrl}"
                 data-fallback="${fallbackImg}"
                 onerror="imgFallback(this)"
                 class="w-full h-full object-cover max-h-[360px]"
                 alt="<c:out value='${field.name}'/>">
            <div class="absolute inset-0 bg-gradient-to-t from-[#0B1220]/85 via-transparent to-[#0B1220]/30 pointer-events-none"></div>
            <div class="absolute top-4 left-4 flex flex-wrap gap-2">
                <span class="ks-badge-metal ks-badge-metal-${field.size}">SÂN ${field.size} NGƯỜI</span>
                <c:if test="${not empty field.surface}">
                    <span class="px-2.5 py-1 rounded-md bg-[#0B1220]/80 border border-white/15 text-xs font-semibold text-slate-200 backdrop-blur-sm">
                        <c:out value="${field.surface}"/>
                    </span>
                </c:if>
            </div>
        </div>

        <div class="p-6 sm:p-8 flex flex-col justify-between gap-5 bg-gradient-to-br from-[#0B1220] to-[#0A3628]/80 ks-tactical-grid">
            <div class="space-y-3">
                <div class="flex flex-wrap items-center gap-2">
                    <c:choose>
                        <c:when test="${field.reviewCount > 0}">
                            <span class="inline-flex items-center gap-1 px-2.5 py-1 rounded-md bg-amber-500/20 border border-amber-400/40 text-amber-300 text-xs font-bold ks-num">
                                <i data-lucide="star" class="w-3.5 h-3.5 fill-current"></i>
                                <fmt:formatNumber value="${field.avgRating}" maxFractionDigits="1"/> · ${field.reviewCount} đánh giá
                            </span>
                        </c:when>
                        <c:otherwise>
                            <span class="inline-flex items-center gap-1 px-2.5 py-1 rounded-md bg-emerald-500/20 border border-emerald-400/40 text-emerald-300 text-xs font-bold">
                                Sân mới lên sàn
                            </span>
                        </c:otherwise>
                    </c:choose>
                    <span class="text-xs text-slate-300 flex items-center gap-1">
                        <i data-lucide="user-round" class="w-3.5 h-3.5 text-[#22C55E]"></i>
                        Chủ sân: <strong class="text-white"><c:out value="${field.ownerName}"/></strong>
                    </span>
                </div>

                <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight leading-tight text-white">
                    <c:out value="${field.name}"/>
                </h1>

                <p class="text-sm text-slate-300 flex items-start gap-2">
                    <i data-lucide="map-pin" class="w-4 h-4 text-[#22C55E] shrink-0 mt-0.5"></i>
                    <span><c:out value="${field.address}"/>, <c:out value="${field.district}"/>, <c:out value="${field.city}"/></span>
                </p>
            </div>

            <%-- Bảng giá 2 cột trên banner --%>
            <div class="grid grid-cols-2 gap-3 ks-num">
                <div class="rounded-xl bg-white/10 border border-emerald-400/35 p-3.5 backdrop-blur-sm">
                    <div class="text-xs font-semibold text-emerald-300">Giá giờ thường</div>
                    <div class="font-display text-2xl sm:text-3xl font-extrabold text-white mt-0.5">
                        <fmt:formatNumber value="${field.priceNormal}" type="number"/>đ<span class="text-xs font-sans font-normal text-slate-300">/giờ</span>
                    </div>
                </div>
                <div class="rounded-xl bg-orange-500/15 border border-orange-400/45 p-3.5 backdrop-blur-sm">
                    <div class="text-xs font-semibold text-orange-300 flex items-center gap-1">
                        <i data-lucide="zap" class="w-3.5 h-3.5"></i> Giờ vàng 17:00–21:00
                    </div>
                    <div class="font-display text-2xl sm:text-3xl font-extrabold text-orange-200 mt-0.5">
                        <fmt:formatNumber value="${field.pricePeak}" type="number"/>đ<span class="text-xs font-sans font-normal text-orange-200/80">/giờ</span>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<%-- LAYOUT 2 CỘT: NỘI DUNG TAB BÊN TRÁI + PITCH GRID ĐẶT LỊCH STICKY BÊN PHẢI --%>
<div class="grid gap-6 lg:grid-cols-[1fr_390px] items-start"
     x-data="{
         tab: '${not empty selectedRating ? 'reviews' : 'schedule'}',
         init() {
             if (window.location.hash === '#reviews') {
                 this.tab = 'reviews';
             }
         }
     }">

    <div class="space-y-6 min-w-0">
        <%-- Thanh Tab gọn --%>
        <div class="ks-card p-1.5 flex flex-wrap gap-1.5" role="tablist">
            <button type="button" @click="tab = 'schedule'"
                    :class="tab === 'schedule' ? 'bg-[#0B1220] text-white dark:bg-[#16A34A]' : 'text-[var(--ks-text-secondary)] hover:bg-[var(--ks-surface-alt)]'"
                    class="flex-1 min-w-[140px] py-2.5 px-3 rounded-lg text-xs sm:text-sm font-bold inline-flex items-center justify-center gap-2 transition-colors cursor-pointer">
                <i data-lucide="calendar-clock" class="w-4 h-4"></i>
                <span>Lịch trống &amp; Đặt sân</span>
            </button>
            <button type="button" @click="tab = 'pricing'"
                    :class="tab === 'pricing' ? 'bg-[#0B1220] text-white dark:bg-[#16A34A]' : 'text-[var(--ks-text-secondary)] hover:bg-[var(--ks-surface-alt)]'"
                    class="flex-1 min-w-[140px] py-2.5 px-3 rounded-lg text-xs sm:text-sm font-bold inline-flex items-center justify-center gap-2 transition-colors cursor-pointer">
                <i data-lucide="receipt" class="w-4 h-4"></i>
                <span>Bảng giá &amp; Tiện ích</span>
            </button>
            <button type="button" @click="tab = 'reviews'"
                    :class="tab === 'reviews' ? 'bg-[#0B1220] text-white dark:bg-[#16A34A]' : 'text-[var(--ks-text-secondary)] hover:bg-[var(--ks-surface-alt)]'"
                    class="flex-1 min-w-[140px] py-2.5 px-3 rounded-lg text-xs sm:text-sm font-bold inline-flex items-center justify-center gap-2 transition-colors cursor-pointer ks-num">
                <i data-lucide="message-square-heart" class="w-4 h-4"></i>
                <span>Đánh giá thực tế (${field.reviewCount})</span>
            </button>
        </div>

        <%-- TAB 1: THÔNG TIN SÂN & LỊCH ĐÃ ĐẶT TRONG NGÀY --%>
        <div x-show="tab === 'schedule'" class="space-y-6">
            <article class="ks-card p-6 space-y-5">
                <div>
                    <h2 class="font-display text-2xl font-extrabold uppercase tracking-tight mb-2">Giới thiệu sân bóng</h2>
                    <p class="text-sm sm:text-base text-[var(--ks-text-secondary)] whitespace-pre-line leading-relaxed">
                        <c:out value="${empty field.description ? 'Sân bóng cỏ nhân tạo đạt chuẩn, hệ thống đèn pha chiếu sáng ban đêm rõ nét, khung giờ mở cửa từ 05:00 đến 23:00 hàng ngày.' : field.description}"/>
                    </p>
                </div>

                <div class="grid sm:grid-cols-3 gap-3 pt-2 border-t border-[var(--ks-border)] text-sm">
                    <div class="rounded-xl p-3.5 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)]">
                        <div class="text-xs text-[var(--ks-text-muted)] font-semibold">Loại sân &amp; Mặt cỏ</div>
                        <div class="font-bold mt-1">Sân ${field.size} · <c:out value="${empty field.surface ? 'Cỏ nhân tạo' : field.surface}"/></div>
                    </div>
                    <div class="rounded-xl p-3.5 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] ks-num">
                        <div class="text-xs text-[var(--ks-text-muted)] font-semibold">Giờ hoạt động</div>
                        <div class="font-bold mt-1">05:00 – 23:00 (30p/slot)</div>
                    </div>
                    <div class="rounded-xl p-3.5 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)]">
                        <div class="text-xs text-[var(--ks-text-muted)] font-semibold">Chính sách hoàn / đổi</div>
                        <div class="font-bold mt-1">Hủy &ge;12h hoàn 100%</div>
                    </div>
                </div>

                <%-- Danh sách các khung giờ đã có đội đặt trong ngày đang xem --%>
                <div class="pt-2 border-t border-[var(--ks-border)]">
                    <div class="flex items-center justify-between gap-2 mb-3">
                        <h3 class="text-sm font-bold uppercase tracking-wider text-[var(--ks-text-muted)]">
                            Lịch đã giữ chỗ ngày <span class="text-[var(--ks-text)] ks-num">${date}</span>
                        </h3>
                        <span class="ks-pill ks-pill-neutral ks-num">${lstBooked.size()} khung</span>
                    </div>
                    <c:choose>
                        <c:when test="${empty lstBooked}">
                            <div class="rounded-xl p-4 bg-emerald-500/10 border border-emerald-500/25 text-sm text-emerald-700 dark:text-emerald-300 flex items-center gap-2">
                                <i data-lucide="check-circle-2" class="w-4 h-4 shrink-0"></i>
                                <span>Ngày ${date} hiện chưa có đội nào giữ chỗ. Bạn có thể chọn bất kỳ khung giờ nào ở bảng bên phải!</span>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="flex flex-wrap gap-2 ks-num">
                                <c:forEach var="bk" items="${lstBooked}">
                                    <span class="ks-pill ks-pill-danger">
                                        <i data-lucide="lock" class="w-3 h-3"></i>
                                        ${bk.startTime.toString().substring(0,5)}–${bk.endTime.toString().substring(0,5)}
                                    </span>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </article>
        </div>

        <%-- TAB 2: BẢNG GIÁ & TIỆN ÍCH ĐI KÈM --%>
        <div x-show="tab === 'pricing'" x-cloak class="space-y-6">
            <article class="ks-card p-6 space-y-5">
                <h2 class="font-display text-2xl font-extrabold uppercase tracking-tight">Bảng giá theo khung giờ (30 phút/block)</h2>

                <div class="ks-table-wrap rounded-xl border border-[var(--ks-border)]">
                    <table class="ks-table ks-num">
                        <thead>
                            <tr>
                                <th>Khung giờ</th>
                                <th>Phân loại</th>
                                <th>Đơn giá / 30 phút</th>
                                <th>Đơn giá / 60 phút</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td class="font-semibold">05:00 – 17:00 &amp; 21:00 – 23:00</td>
                                <td><span class="ks-pill ks-pill-success">Giờ thường</span></td>
                                <td class="font-bold"><fmt:formatNumber value="${field.priceNormal / 2}" type="number"/>đ</td>
                                <td class="font-bold text-[#16A34A]"><fmt:formatNumber value="${field.priceNormal}" type="number"/>đ</td>
                            </tr>
                            <tr>
                                <td class="font-semibold">17:00 – 21:00</td>
                                <td><span class="ks-pill ks-pill-peak"><i data-lucide="zap" class="w-3 h-3"></i> Giờ vàng</span></td>
                                <td class="font-bold"><fmt:formatNumber value="${field.pricePeak / 2}" type="number"/>đ</td>
                                <td class="font-bold text-[#F97316]"><fmt:formatNumber value="${field.pricePeak}" type="number"/>đ</td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <div>
                    <h3 class="font-bold text-base mb-3 flex items-center gap-2">
                        <i data-lucide="package-plus" class="w-4 h-4 text-[#16A34A]"></i> Dịch vụ đi kèm tại sân
                    </h3>
                    <c:choose>
                        <c:when test="${empty lstService}">
                            <p class="text-sm text-[var(--ks-text-muted)]">Sân này hiện chưa cấu hình dịch vụ đi kèm.</p>
                        </c:when>
                        <c:otherwise>
                            <div class="grid gap-2.5 sm:grid-cols-2 ks-num">
                                <c:forEach var="s" items="${lstService}">
                                    <div class="flex items-center justify-between gap-3 rounded-xl px-4 py-3 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)]">
                                        <span class="font-semibold text-sm"><c:out value="${s.name}"/></span>
                                        <span class="font-display text-lg font-extrabold text-[#16A34A]">
                                            <fmt:formatNumber value="${s.price}" type="number"/>đ
                                        </span>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </article>
        </div>

        <%-- TAB 3 (hoặc luôn nhảy tới qua #reviews): ĐÁNH GIÁ THỰC TẾ --%>
        <section x-show="tab === 'reviews'" x-cloak class="ks-card p-6 space-y-5" id="reviews">
            <div class="flex flex-wrap items-center justify-between gap-3">
                <h2 class="font-display text-2xl font-extrabold uppercase tracking-tight flex items-center gap-2">
                    <i data-lucide="message-square-heart" class="w-6 h-6 text-[#16A34A]"></i>
                    <span>Đánh giá từ người đã đá</span>
                </h2>
                <c:if test="${field.reviewCount > 0}">
                    <span class="ks-pill ks-pill-peak ks-num">
                        <i data-lucide="star" class="w-3.5 h-3.5 fill-current"></i>
                        <fmt:formatNumber value="${field.avgRating}" maxFractionDigits="1"/> / 5 · ${field.reviewCount} lượt
                    </span>
                </c:if>
            </div>

            <%-- Thanh tổng quan phân bổ sao 5 -> 1 --%>
            <c:set var="c5" value="0"/><c:set var="c4" value="0"/><c:set var="c3" value="0"/><c:set var="c2" value="0"/><c:set var="c1" value="0"/>
            <c:set var="rTotal" value="${lstReview.size()}"/>
            <c:forEach var="rv" items="${lstReview}">
                <c:if test="${rv.rating == 5}"><c:set var="c5" value="${c5 + 1}"/></c:if>
                <c:if test="${rv.rating == 4}"><c:set var="c4" value="${c4 + 1}"/></c:if>
                <c:if test="${rv.rating == 3}"><c:set var="c3" value="${c3 + 1}"/></c:if>
                <c:if test="${rv.rating == 2}"><c:set var="c2" value="${c2 + 1}"/></c:if>
                <c:if test="${rv.rating == 1}"><c:set var="c1" value="${c1 + 1}"/></c:if>
            </c:forEach>
            <div class="grid gap-5 sm:grid-cols-[170px_1fr] items-center rounded-xl p-4 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)]">
                <div class="text-center sm:border-r sm:border-[var(--ks-border)] sm:pr-4">
                    <div class="font-display text-5xl font-extrabold text-[#F97316] ks-num">
                        <c:choose>
                            <c:when test="${field.reviewCount > 0}"><fmt:formatNumber value="${field.avgRating}" maxFractionDigits="1"/></c:when>
                            <c:otherwise>—</c:otherwise>
                        </c:choose>
                    </div>
                    <div class="text-xs text-[var(--ks-text-muted)] mt-1 ks-num">${field.reviewCount} lượt đánh giá</div>
                </div>
                <div class="space-y-1.5 text-xs ks-num">
                    <c:set var="denom" value="${rTotal > 0 ? rTotal : 1}"/>
                    <c:forEach items="${fn:split('5,4,3,2,1', ',')}" var="stStr">
                        <c:set var="cnt" value="${stStr == '5' ? c5 : (stStr == '4' ? c4 : (stStr == '3' ? c3 : (stStr == '2' ? c2 : c1)))}"/>
                        <div class="flex items-center gap-2">
                            <span class="w-8 font-bold text-right">${stStr}★</span>
                            <div class="flex-1 h-2 rounded-full bg-[var(--ks-surface-muted)] overflow-hidden">
                                <div class="h-full rounded-full bg-[#F97316]" style="width: ${(cnt * 100) / denom}%"></div>
                            </div>
                            <span class="w-7 text-[var(--ks-text-muted)] text-right">${cnt}</span>
                        </div>
                    </c:forEach>
                </div>
            </div>

            <%-- Bộ lọc đánh giá theo số sao 1..5 --%>
            <div class="flex flex-wrap gap-1.5">
                <a href="${ctx}/fields/detail?id=${field.id}&date=${date}#reviews"
                   class="ks-btn ks-btn-xs ${empty selectedRating ? 'ks-btn-primary' : 'ks-btn-outline'}">Tất cả</a>
                <c:forEach begin="1" end="5" var="s">
                    <c:set var="starVal" value="${6 - s}"/>
                    <a href="${ctx}/fields/detail?id=${field.id}&date=${date}&rating=${starVal}#reviews"
                       class="ks-btn ks-btn-xs ks-num ${selectedRating == starVal ? 'ks-btn-peak' : 'ks-btn-outline'}">
                        ${starVal} ★
                    </a>
                </c:forEach>
            </div>

            <c:if test="${not empty reviewableBooking}">
                <form method="post" action="${ctx}/review/create"
                      class="rounded-xl p-4 bg-[var(--ks-surface-alt)] border border-[#16A34A]/40 space-y-3">
                    <p class="font-semibold text-sm">Bạn đã đá tại sân này (lịch <span class="font-mono font-bold">${reviewableBooking.bookingCode}</span>). Chia sẻ cảm nhận thực tế nhé!</p>
                    <input type="hidden" name="bookingId" value="${reviewableBooking.id}">
                    <input type="hidden" name="back" value="/fields/detail?id=${field.id}#reviews">
                    <div class="flex flex-wrap gap-2">
                        <c:forEach begin="1" end="5" var="star">
                            <label class="cursor-pointer inline-flex items-center gap-1 px-3 py-1.5 rounded-lg border border-[var(--ks-border)] bg-[var(--ks-surface)] text-xs font-bold">
                                <input type="radio" name="rating" value="${star}" ${star == 5 ? 'checked' : ''} class="accent-[#F97316]">
                                <span>${star} ★</span>
                            </label>
                        </c:forEach>
                    </div>
                    <textarea name="comment" rows="3" maxlength="500" class="ks-textarea w-full"
                              placeholder="Mặt cỏ, đèn pha, bãi xe, thái độ chủ sân..."></textarea>
                    <button type="submit" class="ks-btn ks-btn-primary ks-btn-sm">Gửi đánh giá</button>
                </form>
            </c:if>

            <c:if test="${empty lstReview}">
                <p class="text-sm text-[var(--ks-text-muted)] py-4 text-center">
                    ${empty selectedRating ? 'Chưa có đánh giá nào. Đội nào đá xong nhớ quay lại đánh giá để giúp đội khác nhé.' : 'Chưa có đánh giá nào ở mức sao này.'}
                </p>
            </c:if>

            <div class="space-y-4">
                <c:forEach var="r" items="${lstReview}">
                    <article class="rounded-xl p-4 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] space-y-2.5">
                        <div class="flex items-center gap-3">
                            <span class="w-10 h-10 rounded-lg bg-[#0B1220] text-white font-display font-bold text-lg flex items-center justify-center uppercase shrink-0">
                                ${r.userName.substring(0,1)}
                            </span>
                            <div class="min-w-0 flex-1">
                                <div class="font-bold text-sm flex flex-wrap items-center gap-2">
                                    <c:out value="${r.userName}"/>
                                    <span class="ks-pill ks-pill-success">
                                        <i data-lucide="badge-check" class="w-3 h-3"></i> Đã đặt sân thực tế
                                    </span>
                                </div>
                                <div class="text-xs text-[var(--ks-text-muted)] ks-num">
                                    <fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy HH:mm"/>
                                </div>
                            </div>
                            <span class="ks-pill ks-pill-peak ks-num">★ ${r.rating}</span>
                        </div>

                        <p class="text-sm whitespace-pre-line"><c:out value="${r.comment}"/></p>

                        <div class="flex items-center gap-2" x-data="{ liked: false, count: 0 }">
                            <button type="button"
                                    @click="liked = !liked; count = liked ? count + 1 : count - 1"
                                    :class="liked ? 'ks-btn ks-btn-primary ks-btn-xs' : 'ks-btn ks-btn-outline ks-btn-xs'">
                                <i data-lucide="thumbs-up" class="w-3.5 h-3.5"></i>
                                <span>Hữu ích</span>
                                <span x-show="count > 0" x-text="'(' + count + ')'" class="ks-num"></span>
                            </button>
                        </div>

                        <c:choose>
                            <c:when test="${not empty r.ownerReply}">
                                <div class="ml-4 sm:ml-6 rounded-lg p-3 bg-[var(--ks-surface)] border-l-4 border-l-[#16A34A] border border-[var(--ks-border)] text-sm">
                                    <span class="font-bold text-xs uppercase tracking-wider text-[#16A34A]">Chủ sân phản hồi</span>
                                    <p class="whitespace-pre-line mt-1"><c:out value="${r.ownerReply}"/></p>
                                </div>
                            </c:when>
                            <c:when test="${not empty sessionScope.currentUser && (sessionScope.currentUser.id == field.ownerId || sessionScope.currentUser.role == 'ADMIN')}">
                                <form method="post" action="${ctx}/owner/reviews" class="ml-4 sm:ml-6 flex gap-2">
                                    <input type="hidden" name="reviewId" value="${r.id}">
                                    <input type="hidden" name="back" value="/fields/detail?id=${field.id}#reviews">
                                    <input type="text" name="reply" maxlength="300" required
                                           placeholder="Phản hồi đánh giá của khách..."
                                           class="ks-input ks-input-sm flex-1">
                                    <button type="submit" class="ks-btn ks-btn-primary ks-btn-sm">Gửi phản hồi</button>
                                </form>
                            </c:when>
                        </c:choose>
                    </article>
                </c:forEach>
            </div>
        </section>
    </div>

    <%-- TIMELINE / PITCH GRID ĐẶT LỊCH STICKY BÊN PHẢI --%>
    <aside id="quick-schedule"
           class="ks-card lg:sticky lg:top-20 overflow-hidden"
           x-data="detailSlotWidget(${field.id}, '${date}', '${today}', ${field.priceNormal}, ${field.pricePeak}, '${ctx}')">
        <div class="px-5 py-3.5 bg-[#0B1220] text-white flex items-center justify-between">
            <h2 class="font-display text-lg font-extrabold uppercase tracking-wide flex items-center gap-2">
                <i data-lucide="calendar-clock" class="w-5 h-5 text-[#22C55E]"></i> Lịch trống theo ngày
            </h2>
            <span class="text-xs text-slate-300 ks-num">30p / ô</span>
        </div>

        <div class="p-5 space-y-4">
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Chọn ngày đá</label>
                <input type="date" x-model="date" :min="today" @change="loadSlots()"
                       class="ks-input w-full ks-num" aria-label="Chọn ngày xem lịch">
            </div>

            <%-- Legend --%>
            <div class="grid grid-cols-2 gap-1.5 text-[11px] font-semibold">
                <span class="flex items-center gap-1.5"><span class="w-3 h-3 rounded bg-emerald-500/20 border border-emerald-500/50"></span> Trống giờ thường</span>
                <span class="flex items-center gap-1.5"><span class="w-3 h-3 rounded bg-orange-500/20 border border-orange-500"></span> Giờ vàng 17h–21h</span>
                <span class="flex items-center gap-1.5"><span class="w-3 h-3 rounded bg-slate-400/35 border border-slate-400/60"></span> Đã đặt / Khóa</span>
                <span class="flex items-center gap-1.5"><span class="w-3 h-3 rounded bg-[#16A34A]"></span> Đang chọn</span>
            </div>

            <div class="slot-grid" style="grid-template-columns: repeat(auto-fill, minmax(58px, 1fr));">
                <template x-for="slot in slots" :key="slot.min">
                    <button type="button"
                            @click="pick(slot)"
                            :disabled="isSlotDisabled(slot)"
                            :class="{
                                'slot-cell': true,
                                'slot-peak': slot.peak && !isSlotDisabled(slot),
                                'slot-booked': slot.booked && !canPickAsEnd(slot),
                                'slot-past': !slot.booked && isSlotDisabled(slot) && !isSelectedEdge(slot.min),
                                'slot-selected': isSelectedEdge(slot.min),
                                'slot-in-range': isInRange(slot.min)
                            }"
                            x-text="slot.label"></button>
                </template>
            </div>

            <div class="rounded-xl p-3 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] text-xs space-y-1 ks-num">
                <div class="font-semibold" x-text="summaryText"></div>
                <template x-if="breakdown.total > 0">
                    <div class="text-[11px] text-[var(--ks-text-muted)] flex flex-wrap gap-x-3 gap-y-0.5 pt-1 border-t border-[var(--ks-border)]">
                        <span x-show="breakdown.normalMinutes > 0">
                            Thường (<span x-text="breakdown.normalMinutes"></span>p): <b class="text-[#16A34A]" x-text="formatVND(breakdown.normalTotal)"></b>
                        </span>
                        <span x-show="breakdown.peakMinutes > 0">
                            Giờ vàng (<span x-text="breakdown.peakMinutes"></span>p): <b class="text-[#F97316]" x-text="formatVND(breakdown.peakTotal)"></b>
                        </span>
                    </div>
                </template>
            </div>

            <ul class="text-xs space-y-1.5 text-[var(--ks-text-muted)]">
                <li class="flex gap-2"><i data-lucide="check" class="w-4 h-4 text-[#16A34A] shrink-0"></i> Đặt theo ô 30 phút, tối thiểu 60 phút</li>
                <li class="flex gap-2"><i data-lucide="check" class="w-4 h-4 text-[#16A34A] shrink-0"></i> Hủy trước 12h hoàn 100%, 6–12h hoàn 50%</li>
                <li class="flex gap-2"><i data-lucide="check" class="w-4 h-4 text-[#16A34A] shrink-0"></i> Đặt cố định theo tuần tối đa 8 buổi</li>
            </ul>

            <a :href="bookingUrl()" class="ks-btn ks-btn-peak ks-btn-lg w-full justify-center font-display uppercase tracking-wider text-base">
                <i data-lucide="calendar-plus" class="w-5 h-5"></i>
                <span x-text="selStart !== null && selEnd !== null ? 'Đặt khung giờ này' : 'Đặt sân ngay'"></span>
            </a>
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
                for (var min = 5 * 60; min <= 23 * 60; min += 30) {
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
            canEndAt(startMin, endMin) {
                if (endMin < startMin + 60 || endMin > startMin + 240 || endMin > 23 * 60) return false;
                for (var m = startMin; m < endMin; m += 30) {
                    var block = this.slots.find(s => s.min === m);
                    if (!block || block.booked || block.past) return false;
                }
                return true;
            },
            canPickAsEnd(slot) {
                return this.selStart !== null && this.selEnd === null && slot.min > this.selStart && this.canEndAt(this.selStart, slot.min);
            },
            isSlotDisabled(slot) {
                if (this.selStart !== null && this.selEnd === null) {
                    if (slot.min > this.selStart) {
                        return !this.canEndAt(this.selStart, slot.min);
                    }
                    if (slot.min === this.selStart) return false;
                }
                return slot.min >= 22 * 60 + 30 || slot.booked || slot.past;
            },
            pick(slot) {
                if (this.isSlotDisabled(slot)) return;
                if (this.selStart === null || (this.selStart !== null && this.selEnd !== null)) {
                    this.selStart = slot.min;
                    this.selEnd = null;
                } else if (slot.min === this.selStart) {
                    this.selStart = null;
                    this.selEnd = null;
                } else if (slot.min > this.selStart) {
                    if (!this.canEndAt(this.selStart, slot.min)) return;
                    this.selEnd = slot.min;
                } else {
                    this.selStart = slot.min;
                    this.selEnd = null;
                }
            },
            isSelectedEdge(min) {
                return (this.selStart !== null && min === this.selStart) || (this.selEnd !== null && min === this.selEnd);
            },
            isInRange(min) {
                return this.selStart !== null && this.selEnd !== null && min > this.selStart && min < this.selEnd;
            },
            get breakdown() {
                if (this.selStart !== null && this.selEnd !== null && typeof calcPriceBreakdown === 'function') {
                    return calcPriceBreakdown(this.toHHMM(this.selStart), this.toHHMM(this.selEnd), priceNormal, pricePeak);
                }
                return { normalMinutes: 0, peakMinutes: 0, normalTotal: 0, peakTotal: 0, total: 0 };
            },
            get summaryText() {
                if (this.selStart !== null && this.selEnd !== null) {
                    return 'Đã chọn ' + this.toHHMM(this.selStart) + ' – ' + this.toHHMM(this.selEnd) + ' · Tạm tính: ' + formatVND(this.breakdown.total);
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
<div class="fixed bottom-0 inset-x-0 z-30 bg-[var(--ks-surface)] border-t border-[var(--ks-border)] px-4 py-3 flex items-center gap-3 lg:hidden shadow-2xl ks-num">
    <div class="flex-1">
        <div class="font-display text-xl font-extrabold text-[#16A34A] leading-none">
            <fmt:formatNumber value="${field.priceNormal}" type="number"/>đ<span class="text-xs font-sans font-normal text-[var(--ks-text-muted)]">/giờ</span>
        </div>
        <div class="text-xs font-semibold text-[#F97316]">Giờ vàng <fmt:formatNumber value="${field.pricePeak}" type="number"/>đ</div>
    </div>
    <a href="${ctx}/booking/create?fieldId=${field.id}&date=${date}" class="ks-btn ks-btn-peak">Đặt sân ngay</a>
</div>
<div class="h-16 lg:hidden"></div>

<jsp:include page="../layout/footer.jsp"/>
