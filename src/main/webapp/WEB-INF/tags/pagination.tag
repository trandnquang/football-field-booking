<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ attribute name="page" required="true" type="java.lang.Integer" %>
<%@ attribute name="totalPages" required="true" type="java.lang.Integer" %>
<%@ attribute name="baseUrl" required="true" type="java.lang.String" %>
<%--
  Custom Tag: Phân trang sắc nét phong cách Stadium Scoreboard.
--%>
<c:if test="${totalPages > 1}">
    <c:set var="sep" value="${baseUrl.contains('?') ? '&' : '?'}"/>
    <nav class="mt-8 flex flex-wrap items-center justify-center gap-1.5 ks-num" aria-label="Phân trang">
        <c:if test="${page > 1}">
            <a href="${baseUrl}${sep}page=${page - 1}"
               class="inline-flex items-center justify-center h-9 px-3 rounded-lg border border-[var(--ks-border)] bg-[var(--ks-surface)] text-[var(--ks-text)] hover:border-[#16A34A] hover:text-[#16A34A] text-sm font-semibold transition-colors"
               aria-label="Trang trước">
                <i data-lucide="chevron-left" class="w-4 h-4"></i>
            </a>
        </c:if>
        <c:forEach begin="1" end="${totalPages}" var="p">
            <a href="${baseUrl}${sep}page=${p}"
               class="inline-flex items-center justify-center min-w-[2.25rem] h-9 px-3 rounded-lg border text-sm font-bold transition-colors ${p == page ? 'bg-[#16A34A] text-white border-[#16A34A] shadow-sm' : 'border-[var(--ks-border)] bg-[var(--ks-surface)] text-[var(--ks-text)] hover:border-[#16A34A] hover:text-[#16A34A]'}">
                ${p}
            </a>
        </c:forEach>
        <c:if test="${page < totalPages}">
            <a href="${baseUrl}${sep}page=${page + 1}"
               class="inline-flex items-center justify-center h-9 px-3 rounded-lg border border-[var(--ks-border)] bg-[var(--ks-surface)] text-[var(--ks-text)] hover:border-[#16A34A] hover:text-[#16A34A] text-sm font-semibold transition-colors"
               aria-label="Trang sau">
                <i data-lucide="chevron-right" class="w-4 h-4"></i>
            </a>
        </c:if>
    </nav>
</c:if>
