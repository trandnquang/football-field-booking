<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="fields">

<div class="flex flex-wrap items-end justify-between gap-3 mb-6">
    <h1 class="text-3xl font-extrabold">Sân của tôi</h1>
    <a href="${pageContext.request.contextPath}/owner/fields/form" class="btn btn-accent text-accent-content">
        <i data-lucide="plus-circle" class="w-5 h-5"></i> Đăng sân mới
    </a>
</div>

<div class="card bg-base-100 shadow-sm overflow-x-auto">
    <table class="table">
        <thead>
            <tr><th>Sân</th><th>Loại</th><th>Giá thường / giờ vàng</th><th>Đánh giá</th><th>Duyệt</th><th>Trạng thái</th><th></th></tr>
        </thead>
        <tbody>
            <c:forEach var="f" items="${lstField}">
                <tr>
                    <td>
                        <div class="font-semibold"><c:out value="${f.name}"/></div>
                        <div class="text-xs opacity-60"><c:out value="${f.district}"/>, <c:out value="${f.city}"/></div>
                    </td>
                    <td><span class="badge badge-primary">Sân ${f.size}</span></td>
                    <td><fmt:formatNumber value="${f.priceNormal}" type="number"/>đ / <fmt:formatNumber value="${f.pricePeak}" type="number"/>đ</td>
                    <td>
                        <c:choose>
                            <c:when test="${f.reviewCount > 0}">★ <fmt:formatNumber value="${f.avgRating}" maxFractionDigits="1"/> (${f.reviewCount})</c:when>
                            <c:otherwise><span class="opacity-50">—</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${f.approvalStatus == 'APPROVED'}"><span class="badge badge-success">Đã duyệt</span></c:when>
                            <c:when test="${f.approvalStatus == 'PENDING'}"><span class="badge badge-warning">Chờ duyệt</span></c:when>
                            <c:otherwise><span class="badge badge-error">Bị từ chối</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <form method="post" action="${pageContext.request.contextPath}/owner/fields" class="flex gap-1">
                            <input type="hidden" name="fieldId" value="${f.id}">
                            <select name="status" class="select select-bordered select-sm" onchange="this.form.submit()">
                                <option value="ACTIVE" ${f.status == 'ACTIVE' ? 'selected' : ''}>Đang hoạt động</option>
                                <option value="MAINTENANCE" ${f.status == 'MAINTENANCE' ? 'selected' : ''}>Bảo trì</option>
                                <option value="INACTIVE" ${f.status == 'INACTIVE' ? 'selected' : ''}>Tạm ẩn</option>
                            </select>
                        </form>
                    </td>
                    <td class="whitespace-nowrap">
                        <a href="${pageContext.request.contextPath}/owner/fields/form?id=${f.id}" class="btn btn-sm btn-outline">Sửa</a>
                        <a href="${pageContext.request.contextPath}/owner/services?fieldId=${f.id}" class="btn btn-sm btn-outline">Dịch vụ</a>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
    <c:if test="${empty lstField}">
        <div class="p-8 text-center opacity-70">Bạn chưa đăng sân nào.</div>
    </c:if>
</div>

</t:dashboard-layout>
