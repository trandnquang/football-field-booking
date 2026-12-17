<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="fields">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="flex flex-wrap items-end justify-between gap-3 mb-6">
    <div>
        <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Field Inventory</div>
        <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Sân của tôi</h1>
    </div>
    <a href="${ctx}/owner/fields/form" class="ks-btn ks-btn-peak">
        <i data-lucide="plus-circle" class="w-4 h-4"></i> Đăng sân mới
    </a>
</div>

<div class="ks-card overflow-hidden">
    <div class="ks-table-wrap">
        <table class="ks-table ks-num">
            <thead>
                <tr>
                    <th>Sân bóng</th>
                    <th>Loại</th>
                    <th>Giá thường / Giờ vàng</th>
                    <th>Đánh giá</th>
                    <th>Duyệt</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="f" items="${lstField}">
                    <tr>
                        <td>
                            <div class="font-bold"><c:out value="${f.name}"/></div>
                            <div class="text-xs text-[var(--ks-text-muted)]"><c:out value="${f.district}"/>, <c:out value="${f.city}"/></div>
                        </td>
                        <td><span class="ks-badge-metal ks-badge-metal-${f.size}">SÂN ${f.size}</span></td>
                        <td>
                            <span class="font-bold text-[#16A34A]"><fmt:formatNumber value="${f.priceNormal}" type="number"/>đ</span>
                            <span class="text-[var(--ks-text-muted)]"> / </span>
                            <span class="font-bold text-[#F97316]"><fmt:formatNumber value="${f.pricePeak}" type="number"/>đ</span>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${f.reviewCount > 0}">
                                    <span class="font-bold text-[#F97316]">★ <fmt:formatNumber value="${f.avgRating}" maxFractionDigits="1"/></span>
                                    <span class="text-xs text-[var(--ks-text-muted)]">(${f.reviewCount})</span>
                                </c:when>
                                <c:otherwise><span class="text-[var(--ks-text-muted)]">—</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${f.approvalStatus == 'APPROVED'}"><span class="ks-pill ks-pill-success">Đã duyệt</span></c:when>
                                <c:when test="${f.approvalStatus == 'PENDING'}"><span class="ks-pill ks-pill-warning">Chờ duyệt</span></c:when>
                                <c:otherwise><span class="ks-pill ks-pill-danger">Bị từ chối</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <form method="post" action="${ctx}/owner/fields" class="inline-flex">
                                <input type="hidden" name="fieldId" value="${f.id}">
                                <select name="status" class="ks-select ks-select-sm" onchange="this.form.submit()">
                                    <option value="ACTIVE" ${f.status == 'ACTIVE' ? 'selected' : ''}>Đang hoạt động</option>
                                    <option value="MAINTENANCE" ${f.status == 'MAINTENANCE' ? 'selected' : ''}>Bảo trì</option>
                                    <option value="INACTIVE" ${f.status == 'INACTIVE' ? 'selected' : ''}>Tạm ẩn</option>
                                </select>
                            </form>
                        </td>
                        <td class="whitespace-nowrap space-x-1.5">
                            <a href="${ctx}/owner/fields/form?id=${f.id}" class="ks-btn ks-btn-outline ks-btn-xs">Sửa</a>
                            <a href="${ctx}/owner/services?fieldId=${f.id}" class="ks-btn ks-btn-outline ks-btn-xs">Dịch vụ</a>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
    <c:if test="${empty lstField}">
        <div class="p-10 text-center text-[var(--ks-text-muted)]">Bạn chưa đăng sân nào.</div>
    </c:if>
</div>

</t:dashboard-layout>
