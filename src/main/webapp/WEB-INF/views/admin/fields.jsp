<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="fields">

<h1 class="text-3xl font-extrabold mb-6">Quản lý & Duyệt sân</h1>

<h2 class="text-xl font-bold mb-3">Sân chờ duyệt (${lstPending.size()})</h2>
<c:if test="${empty lstPending}">
    <div class="alert mb-6">Không có sân nào đang chờ duyệt.</div>
</c:if>
<div class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3 mb-10">
    <c:forEach var="f" items="${lstPending}">
        <article class="card bg-base-100 border border-base-300 shadow-sm overflow-hidden">
            <figure>
                <img src="${empty f.imageUrl ? pageContext.request.contextPath.concat('/assets/img/field-placeholder.svg') : f.imageUrl}"
                     data-fallback="${pageContext.request.contextPath}/assets/img/field-placeholder.svg"
                     onerror="imgFallback(this)" class="field-img" alt="${f.name}" loading="lazy">
            </figure>
            <div class="card-body gap-2">
                <h3 class="card-title text-base"><c:out value="${f.name}"/></h3>
                <p class="text-sm opacity-70">Chủ sân: <c:out value="${f.ownerName}"/> · Sân ${f.size} · <c:out value="${f.district}"/>, <c:out value="${f.city}"/></p>
                <p class="text-sm font-semibold text-primary">
                    <fmt:formatNumber value="${f.priceNormal}" type="number"/>đ
                    <span class="text-accent font-normal">· Giờ vàng <fmt:formatNumber value="${f.pricePeak}" type="number"/>đ</span>
                </p>
                <div class="card-actions flex-wrap gap-1.5 mt-2">
                    <button type="button" class="btn btn-sm btn-outline"
                            onclick="document.getElementById('preview-${f.id}').showModal()">
                        <i data-lucide="eye" class="w-4 h-4"></i> Xem trước
                    </button>
                    <form method="post" action="${pageContext.request.contextPath}/admin/fields" class="inline">
                        <input type="hidden" name="fieldId" value="${f.id}">
                        <input type="hidden" name="action" value="approve">
                        <button type="submit" class="btn btn-sm btn-primary">Duyệt</button>
                    </form>
                    <button type="button" class="btn btn-sm btn-outline btn-error"
                            onclick="document.getElementById('reject-${f.id}').showModal()">Từ chối</button>
                </div>
            </div>
        </article>

        <%-- Modal xem trước thông tin sân --%>
        <dialog id="preview-${f.id}" class="modal">
            <div class="modal-box max-w-2xl">
                <h3 class="font-bold text-lg mb-3"><c:out value="${f.name}"/> (Sân ${f.size})</h3>
                <img src="${empty f.imageUrl ? pageContext.request.contextPath.concat('/assets/img/field-placeholder.svg') : f.imageUrl}"
                     data-fallback="${pageContext.request.contextPath}/assets/img/field-placeholder.svg"
                     onerror="imgFallback(this)" class="field-img rounded-box mb-3" alt="${f.name}">
                <div class="text-sm space-y-1.5">
                    <p><b>Chủ sân:</b> <c:out value="${f.ownerName}"/></p>
                    <p><b>Địa chỉ:</b> <c:out value="${f.address}"/>, <c:out value="${f.district}"/>, <c:out value="${f.city}"/></p>
                    <p><b>Mặt sân:</b> <c:out value="${f.surface}"/></p>
                    <p><b>Giá thường / Giờ vàng:</b> <fmt:formatNumber value="${f.priceNormal}" type="number"/>đ / <fmt:formatNumber value="${f.pricePeak}" type="number"/>đ</p>
                    <p><b>Mô tả:</b></p>
                    <p class="whitespace-pre-line bg-base-200 p-3 rounded-box"><c:out value="${f.description}"/></p>
                </div>
                <div class="modal-action">
                    <button type="button" class="btn" onclick="this.closest('dialog').close()">Đóng</button>
                </div>
            </div>
            <form method="dialog" class="modal-backdrop"><button>Đóng</button></form>
        </dialog>

        <%-- Modal từ chối sân kèm lý do --%>
        <dialog id="reject-${f.id}" class="modal">
            <div class="modal-box">
                <h3 class="font-bold text-lg mb-2">Từ chối sân: <c:out value="${f.name}"/></h3>
                <form method="post" action="${pageContext.request.contextPath}/admin/fields" class="space-y-3">
                    <input type="hidden" name="fieldId" value="${f.id}">
                    <input type="hidden" name="action" value="reject">
                    <div class="form-control">
                        <label class="label"><span class="label-text font-medium">Lý do từ chối (gửi cho chủ sân)</span></label>
                        <textarea name="rejectReason" rows="3" maxlength="300" required
                                  placeholder="Ví dụ: Ảnh sân mờ, địa chỉ chưa rõ ràng hoặc giá chưa hợp lệ..."
                                  class="textarea textarea-bordered w-full"></textarea>
                    </div>
                    <div class="modal-action">
                        <button type="button" class="btn btn-ghost" onclick="this.closest('dialog').close()">Hủy</button>
                        <button type="submit" class="btn btn-error">Xác nhận từ chối</button>
                    </div>
                </form>
            </div>
            <form method="dialog" class="modal-backdrop"><button>Đóng</button></form>
        </dialog>
    </c:forEach>
</div>

<h2 class="text-xl font-bold mb-3">Toàn bộ sân</h2>
<div class="card bg-base-100 border border-base-300 shadow-sm overflow-x-auto">
    <table class="table">
        <thead><tr><th>Sân</th><th>Chủ sân</th><th>Loại</th><th>Giá thường / giờ vàng</th><th>Duyệt</th><th>Trạng thái</th></tr></thead>
        <tbody>
            <c:forEach var="f" items="${lstField}">
                <tr>
                    <td class="font-medium"><c:out value="${f.name}"/></td>
                    <td><c:out value="${f.ownerName}"/></td>
                    <td><span class="badge badge-primary">Sân ${f.size}</span></td>
                    <td><fmt:formatNumber value="${f.priceNormal}" type="number"/>đ / <fmt:formatNumber value="${f.pricePeak}" type="number"/>đ</td>
                    <td>
                        <c:choose>
                            <c:when test="${f.approvalStatus == 'APPROVED'}"><span class="badge badge-success">Đã duyệt</span></c:when>
                            <c:when test="${f.approvalStatus == 'PENDING'}"><span class="badge badge-warning">Chờ duyệt</span></c:when>
                            <c:otherwise><span class="badge badge-error">Bị từ chối</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td><c:out value="${f.status}"/></td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
</div>

</t:dashboard-layout>
