<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="reviews">

<h1 class="text-3xl font-extrabold mb-6">Kiểm duyệt đánh giá</h1>

<c:if test="${empty lstReview}">
    <div class="alert">Chưa có đánh giá nào.</div>
</c:if>

<div class="space-y-4 max-w-4xl">
    <c:forEach var="r" items="${lstReview}">
        <article class="card bg-base-100 shadow-sm ${r.status == 'HIDDEN' ? 'opacity-60' : ''}">
            <div class="card-body gap-2">
                <div class="flex flex-wrap items-center gap-2">
                    <span class="font-semibold"><c:out value="${r.userName}"/></span>
                    <span class="badge badge-ghost"><c:out value="${r.fieldName}"/></span>
                    <span class="text-accent font-bold">★ ${r.rating}</span>
                    <c:choose>
                        <c:when test="${r.status == 'VISIBLE'}"><span class="badge badge-success">Đang hiện</span></c:when>
                        <c:otherwise><span class="badge badge-error">Đã ẩn</span></c:otherwise>
                    </c:choose>
                    <span class="ml-auto text-xs opacity-60"><fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy HH:mm"/></span>
                </div>
                <p class="whitespace-pre-line"><c:out value="${r.comment}"/></p>
                <c:if test="${not empty r.ownerReply}">
                    <div class="bg-base-200 rounded-xl p-3 text-sm">
                        <span class="font-semibold">Chủ sân trả lời:</span>
                        <p class="whitespace-pre-line mt-1"><c:out value="${r.ownerReply}"/></p>
                    </div>
                </c:if>
                <form method="post" action="${pageContext.request.contextPath}/admin/reviews">
                    <input type="hidden" name="reviewId" value="${r.id}">
                    <c:choose>
                        <c:when test="${r.status == 'VISIBLE'}">
                            <input type="hidden" name="action" value="hide">
                            <button type="submit" class="btn btn-sm btn-outline btn-error">Ẩn đánh giá này</button>
                        </c:when>
                        <c:otherwise>
                            <input type="hidden" name="action" value="show">
                            <button type="submit" class="btn btn-sm btn-outline btn-success">Hiện lại</button>
                        </c:otherwise>
                    </c:choose>
                </form>
            </div>
        </article>
    </c:forEach>
</div>

</t:dashboard-layout>
