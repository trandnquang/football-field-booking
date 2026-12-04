<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ attribute name="field" required="true" type="model.Field" %>
<%--
  Custom Tag: Thẻ hiển thị sân bóng theo phong cách Sport-Minimalist.
  - Ảnh sân có xử lý onerror chuyển sang ảnh dự phòng nội bộ /assets/img/field-placeholder.svg
  - Badge loại sân 5/7/11 người
  - Điểm sao đánh giá (màu cam hổ phách Amber)
  - Giá thường (Emerald) và giá giờ vàng (Amber)
--%>
<article class="card bg-base-100 border border-base-300 shadow-sm hover:shadow-md transition-shadow overflow-hidden">
    <figure class="bg-base-200">
        <img src="${empty field.imageUrl ? pageContext.request.contextPath.concat('/assets/img/field-placeholder.svg') : field.imageUrl}"
             data-fallback="${pageContext.request.contextPath}/assets/img/field-placeholder.svg"
             onerror="imgFallback(this)"
             class="field-img"
             alt="<c:out value='${field.name}'/>"
             loading="lazy">
    </figure>
    <div class="card-body p-5 gap-2.5">
        <div class="flex items-start justify-between gap-2">
            <h3 class="card-title text-base font-bold leading-snug">
                <c:out value="${field.name}"/>
            </h3>
            <span class="badge badge-primary shrink-0 font-semibold">Sân ${field.size}</span>
        </div>

        <p class="text-sm opacity-75 flex items-center gap-1.5">
            <i data-lucide="map-pin" class="w-4 h-4 shrink-0"></i>
            <span class="truncate">
                <c:if test="${not empty field.address}"><c:out value="${field.address}"/>, </c:if>
                <c:out value="${field.district}"/>
                <c:if test="${not empty field.city}">, <c:out value="${field.city}"/></c:if>
            </span>
        </p>

        <p class="text-sm flex items-center gap-1.5">
            <c:choose>
                <c:when test="${field.reviewCount > 0}">
                    <span class="font-semibold text-accent flex items-center gap-1">
                        <i data-lucide="star" class="w-4 h-4 fill-current"></i>
                        <fmt:formatNumber value="${field.avgRating}" maxFractionDigits="1"/>
                    </span>
                    <span class="opacity-65">(${field.reviewCount} đánh giá)</span>
                </c:when>
                <c:otherwise>
                    <span class="opacity-60">Chưa có đánh giá</span>
                </c:otherwise>
            </c:choose>
        </p>

        <div class="flex flex-wrap items-baseline gap-x-2 gap-y-0.5 pt-1 border-t border-base-200">
            <span class="font-bold text-primary text-base">
                <fmt:formatNumber value="${field.priceNormal}" type="number"/>đ<span class="text-xs font-normal opacity-70">/giờ</span>
            </span>
            <span class="text-xs font-medium text-accent">
                · Giờ vàng <fmt:formatNumber value="${field.pricePeak}" type="number"/>đ
            </span>
        </div>

        <div class="card-actions justify-end mt-1">
            <a href="${pageContext.request.contextPath}/fields/detail?id=${field.id}" class="btn btn-primary btn-sm w-full sm:w-auto">
                Xem lịch trống <i data-lucide="arrow-right" class="w-4 h-4"></i>
            </a>
        </div>
    </div>
</article>
