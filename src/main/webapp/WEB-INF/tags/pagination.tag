<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ attribute name="page" required="true" type="java.lang.Integer" %>
<%@ attribute name="totalPages" required="true" type="java.lang.Integer" %>
<%@ attribute name="baseUrl" required="true" type="java.lang.String" %>
<%--
  Custom Tag: Phân trang DaisyUI (join).
  baseUrl là URL đã có sẵn query (hoặc chưa), tag sẽ tự nối &page= hoặc ?page=.
--%>
<c:if test="${totalPages > 1}">
    <c:set var="sep" value="${baseUrl.contains('?') ? '&' : '?'}"/>
    <nav class="join mt-8 flex justify-center" aria-label="Phân trang">
        <c:if test="${page > 1}">
            <a href="${baseUrl}${sep}page=${page - 1}" class="join-item btn btn-sm sm:btn-md" aria-label="Trang trước">
                <i data-lucide="chevron-left" class="w-4 h-4"></i>
            </a>
        </c:if>
        <c:forEach begin="1" end="${totalPages}" var="p">
            <a href="${baseUrl}${sep}page=${p}"
               class="join-item btn btn-sm sm:btn-md ${p == page ? 'btn-primary' : ''}">${p}</a>
        </c:forEach>
        <c:if test="${page < totalPages}">
            <a href="${baseUrl}${sep}page=${page + 1}" class="join-item btn btn-sm sm:btn-md" aria-label="Trang sau">
                <i data-lucide="chevron-right" class="w-4 h-4"></i>
            </a>
        </c:if>
    </nav>
</c:if>
