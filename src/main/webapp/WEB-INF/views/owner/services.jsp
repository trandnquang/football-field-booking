<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="fields">

<a href="${pageContext.request.contextPath}/owner/fields" class="link link-hover text-sm flex items-center gap-1 mb-4">
    <i data-lucide="arrow-left" class="w-4 h-4"></i> Quay lại sân của tôi
</a>

<h1 class="text-3xl font-extrabold mb-1">Dịch vụ đi kèm</h1>
<p class="opacity-70 mb-6">Sân: <b><c:out value="${field.name}"/></b> — người chơi tick chọn khi đặt sân.</p>

<div class="grid gap-6 lg:grid-cols-[360px_1fr] items-start">
    <form method="post" action="${pageContext.request.contextPath}/owner/services" class="card bg-base-100 shadow-sm">
        <div class="card-body gap-4">
            <h2 class="font-bold">Thêm dịch vụ mới</h2>
            <input type="hidden" name="fieldId" value="${field.id}">
            <input type="hidden" name="action" value="create">
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Tên dịch vụ</span></label>
                <input type="text" name="name" required maxlength="100" class="input input-bordered w-full" placeholder="Ví dụ: Thùng nước 24 chai">
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Giá (đ)</span></label>
                <input type="number" name="price" required min="1" step="5000" class="input input-bordered w-full" placeholder="100000">
            </div>
            <button type="submit" class="btn btn-primary">Thêm dịch vụ</button>
            <p class="text-xs opacity-60">Gợi ý: nước uống, bib tập, bóng thi đấu, trọng tài, quay video...</p>
        </div>
    </form>

    <div class="card bg-base-100 shadow-sm overflow-x-auto">
        <table class="table">
            <thead><tr><th>Dịch vụ</th><th>Giá</th><th>Trạng thái</th><th></th></tr></thead>
            <tbody>
                <c:forEach var="s" items="${lstService}">
                    <tr>
                        <td class="font-medium"><c:out value="${s.name}"/></td>
                        <td><fmt:formatNumber value="${s.price}" type="number"/>đ</td>
                        <td>
                            <c:choose>
                                <c:when test="${s.status == 'ACTIVE'}"><span class="badge badge-success">Đang bán</span></c:when>
                                <c:otherwise><span class="badge badge-ghost">Tạm ngưng</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <form method="post" action="${pageContext.request.contextPath}/owner/services">
                                <input type="hidden" name="fieldId" value="${field.id}">
                                <input type="hidden" name="serviceId" value="${s.id}">
                                <input type="hidden" name="action" value="toggle">
                                <button type="submit" class="btn btn-sm btn-outline">
                                    ${s.status == 'ACTIVE' ? 'Ngưng bán' : 'Bán lại'}
                                </button>
                            </form>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
        <c:if test="${empty lstService}">
            <div class="p-8 text-center opacity-70">Sân này chưa có dịch vụ đi kèm nào.</div>
        </c:if>
    </div>
</div>

</t:dashboard-layout>
