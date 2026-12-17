<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="fields">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Field Moderation</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Quản lý &amp; Duyệt sân</h1>
</div>

<div class="flex items-center justify-between gap-2 mb-3">
    <h2 class="font-display text-2xl font-extrabold uppercase tracking-wide ks-num">Sân chờ duyệt (${lstPending.size()})</h2>
</div>

<c:if test="${empty lstPending}">
    <div class="ks-card p-5 mb-8 text-sm text-[var(--ks-text-muted)] flex items-center gap-2">
        <i data-lucide="check-circle-2" class="w-5 h-5 text-[#16A34A]"></i>
        <span>Không có sân nào đang chờ duyệt.</span>
    </div>
</c:if>

<div class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3 mb-10">
    <c:forEach var="f" items="${lstPending}">
        <c:set var="fallbackIdx" value="${(f.id % 6) + 1}"/>
        <c:set var="fallbackImg" value="${ctx}/assets/img/fields/pitch-${fallbackIdx}.jpg"/>

        <article class="ks-card overflow-hidden flex flex-col">
            <div class="relative bg-[#0B1220]">
                <img src="${empty f.imageUrl ? fallbackImg : f.imageUrl}"
                     data-fallback="${fallbackImg}"
                     onerror="imgFallback(this)" class="field-img" alt="<c:out value='${f.name}'/>" loading="lazy">
                <span class="absolute top-3 left-3 ks-badge-metal ks-badge-metal-${f.size}">SÂN ${f.size}</span>
                <span class="absolute top-3 right-3 ks-pill ks-pill-warning">Chờ duyệt</span>
            </div>
            <div class="p-4 flex flex-col flex-1 gap-2.5">
                <h3 class="font-bold text-base"><c:out value="${f.name}"/></h3>
                <p class="text-xs text-[var(--ks-text-muted)]">
                    Chủ sân: <b><c:out value="${f.ownerName}"/></b> · <c:out value="${f.district}"/>, <c:out value="${f.city}"/>
                </p>
                <p class="text-sm font-bold text-[#16A34A] ks-num">
                    <fmt:formatNumber value="${f.priceNormal}" type="number"/>đ
                    <span class="text-[#F97316] font-semibold"> · Giờ vàng <fmt:formatNumber value="${f.pricePeak}" type="number"/>đ</span>
                </p>
                <div class="mt-auto flex flex-wrap gap-1.5 pt-2 border-t border-[var(--ks-border)]">
                    <button type="button" class="ks-btn ks-btn-outline ks-btn-xs"
                            onclick="document.getElementById('preview-${f.id}').showModal()">
                        <i data-lucide="eye" class="w-3.5 h-3.5"></i> Xem trước
                    </button>
                    <form method="post" action="${ctx}/admin/fields" class="inline">
                        <input type="hidden" name="fieldId" value="${f.id}">
                        <input type="hidden" name="action" value="approve">
                        <button type="submit" class="ks-btn ks-btn-primary ks-btn-xs">Duyệt</button>
                    </form>
                    <button type="button" class="ks-btn ks-btn-danger-outline ks-btn-xs"
                            onclick="document.getElementById('reject-${f.id}').showModal()">Từ chối</button>
                </div>
            </div>
        </article>

        <%-- Modal xem trước thông tin sân --%>
        <dialog id="preview-${f.id}" class="ks-modal ks-modal-lg">
            <div class="p-6 space-y-4">
                <div class="flex items-center justify-between">
                    <h3 class="font-display text-2xl font-extrabold uppercase"><c:out value="${f.name}"/> (Sân ${f.size})</h3>
                    <button type="button" onclick="this.closest('dialog').close()" class="p-1 rounded-lg hover:bg-[var(--ks-surface-muted)]">
                        <i data-lucide="x" class="w-4 h-4"></i>
                    </button>
                </div>
                <img src="${empty f.imageUrl ? fallbackImg : f.imageUrl}"
                     data-fallback="${fallbackImg}"
                     onerror="imgFallback(this)" class="field-img rounded-xl" alt="<c:out value='${f.name}'/>">
                <div class="text-sm space-y-1.5 ks-num">
                    <p><b>Chủ sân:</b> <c:out value="${f.ownerName}"/></p>
                    <p><b>Địa chỉ:</b> <c:out value="${f.address}"/>, <c:out value="${f.district}"/>, <c:out value="${f.city}"/></p>
                    <p><b>Mặt sân:</b> <c:out value="${f.surface}"/></p>
                    <p><b>Giá thường / Giờ vàng:</b> <fmt:formatNumber value="${f.priceNormal}" type="number"/>đ / <fmt:formatNumber value="${f.pricePeak}" type="number"/>đ</p>
                    <p><b>Mô tả:</b></p>
                    <p class="whitespace-pre-line bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] p-3 rounded-xl"><c:out value="${f.description}"/></p>
                </div>
                <div class="flex justify-end">
                    <button type="button" class="ks-btn ks-btn-outline" onclick="this.closest('dialog').close()">Đóng</button>
                </div>
            </div>
        </dialog>

        <%-- Modal từ chối sân kèm lý do --%>
        <dialog id="reject-${f.id}" class="ks-modal">
            <div class="p-6 space-y-4">
                <div class="flex items-center justify-between">
                    <h3 class="font-display text-2xl font-extrabold uppercase">Từ chối sân: <c:out value="${f.name}"/></h3>
                    <button type="button" onclick="this.closest('dialog').close()" class="p-1 rounded-lg hover:bg-[var(--ks-surface-muted)]">
                        <i data-lucide="x" class="w-4 h-4"></i>
                    </button>
                </div>
                <form method="post" action="${ctx}/admin/fields" class="space-y-4">
                    <input type="hidden" name="fieldId" value="${f.id}">
                    <input type="hidden" name="action" value="reject">
                    <div>
                        <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Lý do từ chối (gửi cho chủ sân)</label>
                        <textarea name="rejectReason" rows="3" maxlength="300" required
                                  placeholder="Ví dụ: Ảnh sân mờ, địa chỉ chưa rõ ràng hoặc giá chưa hợp lệ..."
                                  class="ks-textarea w-full"></textarea>
                    </div>
                    <div class="flex justify-end gap-2">
                        <button type="button" class="ks-btn ks-btn-outline" onclick="this.closest('dialog').close()">Hủy</button>
                        <button type="submit" class="ks-btn ks-btn-danger">Xác nhận từ chối</button>
                    </div>
                </form>
            </div>
        </dialog>
    </c:forEach>
</div>

<h2 class="font-display text-2xl font-extrabold uppercase tracking-wide mb-3">Toàn bộ sân</h2>
<div class="ks-card overflow-hidden">
    <div class="ks-table-wrap">
        <table class="ks-table ks-num">
            <thead><tr><th>Sân</th><th>Chủ sân</th><th>Loại</th><th>Giá thường / giờ vàng</th><th>Duyệt</th><th>Trạng thái</th></tr></thead>
            <tbody>
                <c:forEach var="f" items="${lstField}">
                    <tr>
                        <td class="font-bold"><c:out value="${f.name}"/></td>
                        <td><c:out value="${f.ownerName}"/></td>
                        <td><span class="ks-badge-metal ks-badge-metal-${f.size}">SÂN ${f.size}</span></td>
                        <td>
                            <span class="font-bold text-[#16A34A]"><fmt:formatNumber value="${f.priceNormal}" type="number"/>đ</span>
                            <span class="text-[var(--ks-text-muted)]"> / </span>
                            <span class="font-bold text-[#F97316]"><fmt:formatNumber value="${f.pricePeak}" type="number"/>đ</span>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${f.approvalStatus == 'APPROVED'}"><span class="ks-pill ks-pill-success">Đã duyệt</span></c:when>
                                <c:when test="${f.approvalStatus == 'PENDING'}"><span class="ks-pill ks-pill-warning">Chờ duyệt</span></c:when>
                                <c:otherwise><span class="ks-pill ks-pill-danger">Bị từ chối</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td><span class="ks-pill ks-pill-neutral"><c:out value="${f.status}"/></span></td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

</t:dashboard-layout>
