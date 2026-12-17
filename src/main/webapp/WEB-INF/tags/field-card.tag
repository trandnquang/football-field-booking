<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ attribute name="field" required="true" type="model.Field" %>
<%--
  Custom Tag: Thẻ sân bóng Stadium Matchday.
  - Chọn ảnh fallback đa dạng theo (field.id % 6) + 1 trong /assets/img/fields/pitch-N.jpg
  - Flex column + mt-auto đảm bảo mọi nút CTA thẳng hàng tuyệt đối trên lưới 3 cột
  - Khối giá tách bạch Giờ thường vs Giờ vàng 17h-21h
--%>
<c:set var="fallbackIdx" value="${(field.id % 6) + 1}"/>
<c:set var="fallbackImg" value="${pageContext.request.contextPath}/assets/img/fields/pitch-${fallbackIdx}.jpg"/>

<article class="ks-card ks-card-hover overflow-hidden flex flex-col h-full">
    <a href="${pageContext.request.contextPath}/fields/detail?id=${field.id}" class="relative block overflow-hidden bg-[#0B1220] group">
        <img src="${empty field.imageUrl ? fallbackImg : field.imageUrl}"
             data-fallback="${fallbackImg}"
             onerror="imgFallback(this)"
             class="field-img group-hover:scale-105 transition-transform duration-300"
             alt="<c:out value='${field.name}'/>"
             loading="lazy">
        <div class="absolute inset-x-0 bottom-0 h-14 bg-gradient-to-t from-[#0B1220]/70 to-transparent pointer-events-none"></div>

        <%-- Top-left: Metallic size badge --%>
        <span class="absolute top-3 left-3 ks-badge-metal ks-badge-metal-${field.size}">
            SÂN ${field.size}
        </span>

        <%-- Top-right: Rating or NEW badge --%>
        <c:choose>
            <c:when test="${field.reviewCount > 0}">
                <span class="absolute top-3 right-3 inline-flex items-center gap-1 px-2 py-1 rounded-md bg-[#0B1220]/85 backdrop-blur-sm border border-amber-400/40 text-amber-300 text-xs font-bold ks-num shadow">
                    <i data-lucide="star" class="w-3.5 h-3.5 fill-current"></i>
                    <fmt:formatNumber value="${field.avgRating}" maxFractionDigits="1"/>
                    <span class="text-slate-300 font-normal">(${field.reviewCount})</span>
                </span>
            </c:when>
            <c:otherwise>
                <span class="absolute top-3 right-3 inline-flex items-center gap-1 px-2 py-1 rounded-md bg-[#16A34A]/90 text-white text-[11px] font-bold uppercase tracking-wider shadow">
                    MỚI
                </span>
            </c:otherwise>
        </c:choose>
    </a>

    <div class="p-4 sm:p-5 flex flex-col flex-1 gap-3">
        <div>
            <h3 class="text-base font-bold leading-snug line-clamp-2 min-h-[2.75rem]">
                <a href="${pageContext.request.contextPath}/fields/detail?id=${field.id}" class="hover:text-[#16A34A] transition-colors">
                    <c:out value="${field.name}"/>
                </a>
            </h3>

            <p class="mt-1.5 text-xs sm:text-sm text-[var(--ks-text-muted)] flex items-center gap-1.5">
                <i data-lucide="map-pin" class="w-3.5 h-3.5 text-[#16A34A] shrink-0"></i>
                <span class="truncate">
                    <c:if test="${not empty field.address}"><c:out value="${field.address}"/>, </c:if>
                    <c:out value="${field.district}"/>
                    <c:if test="${not empty field.city}">, <c:out value="${field.city}"/></c:if>
                </span>
            </p>
        </div>

        <c:if test="${not empty field.surface}">
            <div class="flex items-center gap-1.5 text-xs text-[var(--ks-text-muted)]">
                <i data-lucide="layers" class="w-3.5 h-3.5 shrink-0"></i>
                <span class="truncate"><c:out value="${field.surface}"/></span>
            </div>
        </c:if>

        <%-- 2-column Price Scoreboard --%>
        <div class="grid grid-cols-2 gap-2 pt-1 ks-num">
            <div class="rounded-lg px-2.5 py-2 bg-emerald-500/10 border border-emerald-500/25">
                <div class="text-[11px] font-semibold text-emerald-700 dark:text-emerald-400">Giờ thường</div>
                <div class="font-display text-lg font-extrabold text-[#16A34A] leading-tight">
                    <fmt:formatNumber value="${field.priceNormal}" type="number"/>đ<span class="text-[11px] font-sans font-normal text-[var(--ks-text-muted)]">/h</span>
                </div>
            </div>
            <div class="rounded-lg px-2.5 py-2 bg-orange-500/10 border border-orange-500/35">
                <div class="text-[11px] font-semibold text-orange-700 dark:text-orange-400 flex items-center gap-1">
                    <i data-lucide="zap" class="w-3 h-3"></i> 17h–21h
                </div>
                <div class="font-display text-lg font-extrabold text-[#F97316] leading-tight">
                    <fmt:formatNumber value="${field.pricePeak}" type="number"/>đ<span class="text-[11px] font-sans font-normal text-[var(--ks-text-muted)]">/h</span>
                </div>
            </div>
        </div>

        <div class="mt-auto pt-2">
            <a href="${pageContext.request.contextPath}/fields/detail?id=${field.id}"
               class="ks-btn ks-btn-primary w-full justify-center">
                <span>Xem lịch trống &amp; Đặt sân</span>
                <i data-lucide="arrow-right" class="w-4 h-4"></i>
            </a>
        </div>
    </div>
</article>
