<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="reviews">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Reputation Management</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Đánh giá sân của tôi</h1>
    <p class="text-sm text-[var(--ks-text-muted)]">Trả lời bình luận thực tế để tăng uy tín với các đội bóng mới.</p>
</div>

<c:if test="${empty lstReview}">
    <div class="ks-card p-10 text-center space-y-2 max-w-4xl">
        <i data-lucide="message-square-off" class="w-10 h-10 mx-auto text-[var(--ks-text-muted)]"></i>
        <p class="font-bold">Chưa có đánh giá nào</p>
        <p class="text-sm text-[var(--ks-text-muted)]">Đánh giá sẽ hiện khi người chơi đá xong và viết nhận xét.</p>
    </div>
</c:if>

<div class="space-y-4 max-w-4xl">
    <c:forEach var="r" items="${lstReview}">
        <article class="ks-card p-5 space-y-3">
            <div class="flex flex-wrap items-center gap-2">
                <span class="font-bold"><c:out value="${r.userName}"/></span>
                <span class="ks-pill ks-pill-neutral"><c:out value="${r.fieldName}"/></span>
                <span class="ks-pill ks-pill-peak ks-num ml-auto">★ ${r.rating}</span>
                <c:if test="${r.status == 'HIDDEN'}"><span class="ks-pill ks-pill-danger">Đã bị Admin ẩn</span></c:if>
            </div>
            <p class="text-sm whitespace-pre-line"><c:out value="${r.comment}"/></p>
            <div class="text-xs text-[var(--ks-text-muted)] ks-num"><fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy HH:mm"/></div>
            <c:choose>
                <c:when test="${not empty r.ownerReply}">
                    <div class="rounded-xl p-3.5 bg-[var(--ks-surface-alt)] border-l-4 border-l-[#16A34A] border border-[var(--ks-border)] text-sm">
                        <span class="font-bold text-xs uppercase tracking-wider text-[#16A34A]">Bạn đã trả lời</span>
                        <p class="whitespace-pre-line mt-1"><c:out value="${r.ownerReply}"/></p>
                    </div>
                </c:when>
                <c:otherwise>
                    <form method="post" action="${ctx}/owner/reviews" class="flex gap-2 pt-1">
                        <input type="hidden" name="reviewId" value="${r.id}">
                        <input type="text" name="reply" required maxlength="500" class="ks-input flex-1"
                               placeholder="Trả lời bình luận này...">
                        <button type="submit" class="ks-btn ks-btn-primary">Trả lời</button>
                    </form>
                </c:otherwise>
            </c:choose>
        </article>
    </c:forEach>
</div>

</t:dashboard-layout>
