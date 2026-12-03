<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-2xl font-bold mb-4">Quan ly san</h1>
<h2 class="font-bold mb-3">San cho duyet (${lstPending.size()})</h2>
<c:choose>
    <c:when test="${empty lstPending}"><p class="text-zinc-500 mb-6">Khong co san nao cho duyet.</p></c:when>
    <c:otherwise>
        <div class="overflow-x-auto border border-amber-300 dark:border-amber-800 rounded-2xl mb-8">
            <table><thead><tr><th>Ten san</th><th>Chu san</th><th>Loai</th><th>Khu vuc</th><th>Gia</th><th></th></tr></thead>
            <tbody><c:forEach var="f" items="${lstPending}"><tr>
                <td><strong><c:out value="${f.name}"/></strong></td><td><c:out value="${f.ownerName}"/></td><td>San ${f.size}</td>
                <td><c:out value="${f.district}"/> · <c:out value="${f.city}"/></td>
                <td><fmt:formatNumber value="${f.priceNormal}"/>d / <fmt:formatNumber value="${f.pricePeak}"/>d</td>
                <td class="whitespace-nowrap">
                    <form action="${pageContext.request.contextPath}/admin/fields" method="post" class="inline mr-3">
                        <input type="hidden" name="fieldId" value="${f.id}"><input type="hidden" name="action" value="approve">
                        <button class="text-emerald-600 font-medium">Duyet</button>
                    </form>
                    <form action="${pageContext.request.contextPath}/admin/fields" method="post" class="inline">
                        <input type="hidden" name="fieldId" value="${f.id}"><input type="hidden" name="action" value="reject">
                        <button class="text-red-600">Tu choi</button>
                    </form>
                </td>
            </tr></c:forEach></tbody></table>
        </div>
    </c:otherwise>
</c:choose>

<h2 class="font-bold mb-3">Toan bo san</h2>
<div class="overflow-x-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl">
    <table><thead><tr><th>Ten san</th><th>Chu san</th><th>Loai</th><th>Duyet</th><th>Trang thai</th></tr></thead>
    <tbody><c:forEach var="f" items="${lstField}"><tr>
        <td><c:out value="${f.name}"/></td><td><c:out value="${f.ownerName}"/></td><td>San ${f.size}</td><td>${f.approvalStatus}</td><td>${f.status}</td>
    </tr></c:forEach></tbody></table>
</div>

<jsp:include page="../layout/footer.jsp"/>
