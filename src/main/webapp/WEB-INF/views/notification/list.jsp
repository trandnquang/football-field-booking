<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-3xl font-extrabold mb-6">Thông báo</h1>

<c:if test="${empty lstNotification}">
    <div class="card bg-base-100 shadow-sm">
        <div class="card-body items-center text-center py-12">
            <i data-lucide="bell-off" class="w-12 h-12 opacity-40"></i>
            <p class="font-semibold">Chưa có thông báo nào</p>
            <p class="opacity-70 text-sm">Thông báo về lịch đặt, hủy lịch và đánh giá sẽ hiện ở đây.</p>
        </div>
    </div>
</c:if>

<div class="space-y-3 max-w-3xl">
    <c:forEach var="n" items="${lstNotification}">
        <article class="card bg-base-100 shadow-sm ${n.read ? 'opacity-70' : 'border-l-4 border-primary'}">
            <div class="card-body py-4 gap-1">
                <div class="flex items-center justify-between gap-2">
                    <h3 class="font-semibold"><c:out value="${n.title}"/></h3>
                    <span class="text-xs opacity-60 shrink-0"><fmt:formatDate value="${n.createdAt}" pattern="dd/MM/yyyy HH:mm"/></span>
                </div>
                <p class="text-sm opacity-80 whitespace-pre-line"><c:out value="${n.content}"/></p>
            </div>
        </article>
    </c:forEach>
</div>

<jsp:include page="../layout/footer.jsp"/>
