<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="reviews">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Content Moderation</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Kiểm duyệt đánh giá</h1>
</div>

<c:if test="${empty lstReview}">
    <div class="ks-card p-8 text-center text-[var(--ks-text-muted)] max-w-4xl">Chưa có đánh giá nào.</div>
</c:if>

<div class="space-y-4 max-w-4xl">
    <c:forEach var="r" items="${lstReview}">
        <article class="ks-card p-5 space-y-3 ${r.status == 'HIDDEN' ? 'opacity-65' : ''}">
            <div class="flex flex-wrap items-center gap-2">
                <span class="font-bold"><c:out value="${r.userName}"/></span>
                <span class="ks-pill ks-pill-neutral"><c:out value="${r.fieldName}"/></span>
                <span class="ks-pill ks-pill-peak ks-num">★ ${r.rating}</span>
                <c:choose>
                    <c:when test="${r.status == 'VISIBLE'}"><span class="ks-pill ks-pill-success">Đang hiện</span></c:when>
                    <c:otherwise><span class="ks-pill ks-pill-danger">Đã ẩn</span></c:otherwise>
                </c:choose>
                <span class="ml-auto text-xs text-[var(--ks-text-muted)] ks-num"><fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy HH:mm"/></span>
            </div>
            <p class="text-sm whitespace-pre-line"><c:out value="${r.comment}"/></p>
            <c:if test="${not empty r.ownerReply}">
                <div class="rounded-xl p-3 bg-[var(--ks-surface-alt)] border-l-4 border-l-[#16A34A] border border-[var(--ks-border)] text-sm">
                    <span class="font-bold text-xs uppercase tracking-wider text-[#16A34A]">Chủ sân trả lời:</span>
                    <p class="whitespace-pre-line mt-1"><c:out value="${r.ownerReply}"/></p>
                </div>
            </c:if>
            <form method="post" action="${ctx}/admin/reviews">
                <input type="hidden" name="reviewId" value="${r.id}">
                <c:choose>
                    <c:when test="${r.status == 'VISIBLE'}">
                        <input type="hidden" name="action" value="hide">
                        <button type="submit" class="ks-btn ks-btn-danger-outline ks-btn-xs">Ẩn đánh giá này</button>
                    </c:when>
                    <c:otherwise>
                        <input type="hidden" name="action" value="show">
                        <button type="submit" class="ks-btn ks-btn-primary ks-btn-xs">Hiện lại</button>
                    </c:otherwise>
                </c:choose>
            </form>
        </article>
    </c:forEach>
</div>

</t:dashboard-layout>
