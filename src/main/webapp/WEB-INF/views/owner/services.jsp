<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="fields">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<a href="${ctx}/owner/fields" class="inline-flex items-center gap-1.5 text-sm font-semibold text-[var(--ks-text-muted)] hover:text-[#16A34A] mb-4">
    <i data-lucide="arrow-left" class="w-4 h-4"></i> Quay lại sân của tôi
</a>

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Add-On Services</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Dịch vụ đi kèm</h1>
    <p class="text-sm text-[var(--ks-text-muted)]">Sân: <b><c:out value="${field.name}"/></b> — người chơi tick chọn khi đặt sân.</p>
</div>

<div class="grid gap-6 lg:grid-cols-[360px_1fr] items-start">
    <form method="post" action="${ctx}/owner/services" class="ks-card p-6 space-y-4">
        <h2 class="font-display text-xl font-extrabold uppercase">Thêm dịch vụ mới</h2>
        <input type="hidden" name="fieldId" value="${field.id}">
        <input type="hidden" name="action" value="create">
        <div>
            <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Tên dịch vụ</label>
            <input type="text" name="name" required maxlength="100" class="ks-input w-full" placeholder="Ví dụ: Thùng nước 24 chai">
        </div>
        <div>
            <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Giá (đ)</label>
            <input type="number" name="price" required min="1" step="5000" class="ks-input w-full ks-num" placeholder="100000">
        </div>
        <button type="submit" class="ks-btn ks-btn-primary w-full justify-center">Thêm dịch vụ</button>
        <p class="text-xs text-[var(--ks-text-muted)]">Gợi ý: nước uống, bib tập, bóng thi đấu, trọng tài, quay video...</p>
    </form>

    <div class="ks-card overflow-hidden">
        <div class="ks-table-wrap">
            <table class="ks-table ks-num">
                <thead><tr><th>Dịch vụ</th><th>Giá</th><th>Trạng thái</th><th></th></tr></thead>
                <tbody>
                    <c:forEach var="s" items="${lstService}">
                        <tr>
                            <td class="font-semibold"><c:out value="${s.name}"/></td>
                            <td class="font-bold text-[#16A34A]"><fmt:formatNumber value="${s.price}" type="number"/>đ</td>
                            <td>
                                <c:choose>
                                    <c:when test="${s.status == 'ACTIVE'}"><span class="ks-pill ks-pill-success">Đang bán</span></c:when>
                                    <c:otherwise><span class="ks-pill ks-pill-neutral">Tạm ngưng</span></c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <form method="post" action="${ctx}/owner/services">
                                    <input type="hidden" name="fieldId" value="${field.id}">
                                    <input type="hidden" name="serviceId" value="${s.id}">
                                    <input type="hidden" name="action" value="toggle">
                                    <button type="submit" class="ks-btn ks-btn-outline ks-btn-xs">
                                        ${s.status == 'ACTIVE' ? 'Ngưng bán' : 'Bán lại'}
                                    </button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
        <c:if test="${empty lstService}">
            <div class="p-8 text-center text-[var(--ks-text-muted)]">Sân này chưa có dịch vụ đi kèm nào.</div>
        </c:if>
    </div>
</div>

</t:dashboard-layout>
