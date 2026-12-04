<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="reviews">

<h1 class="text-3xl font-extrabold mb-1">Đánh giá sân của tôi</h1>
<p class="opacity-70 mb-6">Trả lời bình luận để tăng uy tín với đội bóng mới.</p>

<c:if test="${empty lstReview}">
    <div class="card bg-base-100 shadow-sm">
        <div class="card-body items-center text-center py-12">
            <i data-lucide="message-square-off" class="w-12 h-12 opacity-40"></i>
            <p class="font-semibold">Chưa có đánh giá nào</p>
            <p class="opacity-70 text-sm">Đánh giá sẽ hiện khi người chơi đá xong và viết nhận xét.</p>
        </div>
    </div>
</c:if>

<div class="space-y-4 max-w-4xl">
    <c:forEach var="r" items="${lstReview}">
        <article class="card bg-base-100 shadow-sm">
            <div class="card-body gap-3">
                <div class="flex flex-wrap items-center gap-2">
                    <span class="font-semibold"><c:out value="${r.userName}"/></span>
                    <span class="badge badge-ghost"><c:out value="${r.fieldName}"/></span>
                    <span class="text-accent font-bold ml-auto">★ ${r.rating}</span>
                    <c:if test="${r.status == 'HIDDEN'}"><span class="badge badge-error">Đã bị Admin ẩn</span></c:if>
                </div>
                <p class="whitespace-pre-line"><c:out value="${r.comment}"/></p>
                <div class="text-xs opacity-60"><fmt:formatDate value="${r.createdAt}" pattern="dd/MM/yyyy HH:mm"/></div>
                <c:choose>
                    <c:when test="${not empty r.ownerReply}">
                        <div class="bg-base-200 rounded-xl p-3 text-sm">
                            <span class="font-semibold">Bạn đã trả lời:</span>
                            <p class="whitespace-pre-line mt-1"><c:out value="${r.ownerReply}"/></p>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <form method="post" action="${pageContext.request.contextPath}/owner/reviews" class="flex gap-2">
                            <input type="hidden" name="reviewId" value="${r.id}">
                            <input type="text" name="reply" required maxlength="500" class="input input-bordered flex-1"
                                   placeholder="Trả lời bình luận này...">
                            <button type="submit" class="btn btn-primary">Trả lời</button>
                        </form>
                    </c:otherwise>
                </c:choose>
            </div>
        </article>
    </c:forEach>
</div>

</t:dashboard-layout>
