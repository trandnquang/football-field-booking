<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="dashboard">

<div class="flex flex-wrap items-end justify-between gap-3 mb-6">
    <div>
        <h1 class="text-3xl font-extrabold">Kênh chủ sân</h1>
        <p class="opacity-70">Xin chào <c:out value="${sessionScope.currentUser.fullName}"/> — quản lý sân và lịch đặt của bạn.</p>
    </div>
    <a href="${pageContext.request.contextPath}/owner/fields/form" class="btn btn-primary">
        <i data-lucide="plus-circle" class="w-5 h-5"></i> Đăng sân mới
    </a>
</div>

<div class="stats stats-vertical md:stats-horizontal border border-base-300 shadow-sm bg-base-100 w-full mb-6">
    <div class="stat">
        <div class="stat-figure text-primary"><i data-lucide="calendar-check" class="w-8 h-8"></i></div>
        <div class="stat-title">Tổng lượt đặt</div>
        <div class="stat-value">${bookingCount}</div>
        <div class="stat-desc">${fieldCount} sân đang quản lý</div>
    </div>
    <div class="stat">
        <div class="stat-figure text-primary"><i data-lucide="wallet" class="w-8 h-8"></i></div>
        <div class="stat-title">Doanh thu thực nhận</div>
        <div class="stat-value text-2xl text-primary"><fmt:formatNumber value="${revenue}" type="number"/>đ</div>
        <div class="stat-desc">Từ các lịch đã xác nhận / hoàn thành</div>
    </div>
    <div class="stat">
        <div class="stat-figure text-accent"><i data-lucide="flame" class="w-8 h-8"></i></div>
        <div class="stat-title">Tỷ lệ lấp đầy giờ vàng</div>
        <div class="stat-value text-accent">${peakFillRate}%</div>
        <div class="stat-desc">Khung 17:00–21:00 (7 ngày gần nhất)</div>
    </div>
</div>

<h2 class="text-xl font-bold mb-3">Sân của bạn</h2>
<c:if test="${empty lstField}">
    <div class="alert">Bạn chưa có sân nào. Bấm "Đăng sân mới" để bắt đầu.</div>
</c:if>
<div class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
    <c:forEach var="f" items="${lstField}">
        <article class="card bg-base-100 border border-base-300 shadow-sm overflow-hidden">
            <figure>
                <img src="${empty f.imageUrl ? pageContext.request.contextPath.concat('/assets/img/field-placeholder.svg') : f.imageUrl}"
                     data-fallback="${pageContext.request.contextPath}/assets/img/field-placeholder.svg"
                     onerror="imgFallback(this)" class="field-img" alt="${f.name}" loading="lazy">
            </figure>
            <div class="card-body gap-2">
                <h3 class="card-title text-base"><c:out value="${f.name}"/></h3>
                <div class="flex flex-wrap gap-1">
                    <span class="badge badge-primary">Sân ${f.size}</span>
                    <c:choose>
                        <c:when test="${f.approvalStatus == 'APPROVED'}"><span class="badge badge-success">Đã duyệt</span></c:when>
                        <c:when test="${f.approvalStatus == 'PENDING'}"><span class="badge badge-warning">Chờ duyệt</span></c:when>
                        <c:otherwise><span class="badge badge-error">Bị từ chối</span></c:otherwise>
                    </c:choose>
                    <c:if test="${f.reviewCount > 0}"><span class="badge badge-ghost">★ <fmt:formatNumber value="${f.avgRating}" maxFractionDigits="1"/> (${f.reviewCount})</span></c:if>
                </div>
                <div class="card-actions mt-1">
                    <a href="${pageContext.request.contextPath}/owner/fields/form?id=${f.id}" class="btn btn-sm btn-outline">Sửa</a>
                    <a href="${pageContext.request.contextPath}/owner/services?fieldId=${f.id}" class="btn btn-sm btn-outline">Dịch vụ</a>
                </div>
            </div>
        </article>
    </c:forEach>
</div>

</t:dashboard-layout>
