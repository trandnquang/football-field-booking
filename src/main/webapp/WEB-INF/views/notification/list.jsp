<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Matchday Alerts</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Thông báo</h1>
</div>

<c:if test="${empty lstNotification}">
    <div class="ks-card p-12 text-center space-y-3 max-w-3xl">
        <div class="w-14 h-14 mx-auto rounded-2xl bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] flex items-center justify-center text-[var(--ks-text-muted)]">
            <i data-lucide="bell-off" class="w-7 h-7"></i>
        </div>
        <p class="font-bold">Chưa có thông báo nào</p>
        <p class="text-sm text-[var(--ks-text-muted)]">Thông báo về lịch đặt, hủy lịch, duyệt sân và đánh giá sẽ hiện ở đây.</p>
    </div>
</c:if>

<div class="space-y-3 max-w-3xl">
    <c:forEach var="n" items="${lstNotification}">
        <article class="ks-card p-4 sm:p-5 ${n.read ? 'opacity-75' : 'border-l-4 border-l-[#16A34A]'}">
            <div class="flex items-start justify-between gap-3">
                <h3 class="font-bold text-base"><c:out value="${n.title}"/></h3>
                <span class="text-xs text-[var(--ks-text-muted)] shrink-0 ks-num">
                    <fmt:formatDate value="${n.createdAt}" pattern="dd/MM/yyyy HH:mm"/>
                </span>
            </div>
            <p class="text-sm text-[var(--ks-text-secondary)] whitespace-pre-line mt-1.5"><c:out value="${n.content}"/></p>
        </article>
    </c:forEach>
</div>

<jsp:include page="../layout/footer.jsp"/>
