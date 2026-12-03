<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<div class="flex items-center justify-between mb-4">
    <h1 class="text-2xl font-bold">San cua toi</h1>
    <a href="${pageContext.request.contextPath}/owner/fields/form" class="bg-emerald-600 text-white rounded-xl px-5 py-2">Dang san moi</a>
</div>
<c:choose>
    <c:when test="${empty lstField}"><p class="text-zinc-500">Ban chua dang san nao. Bam "Dang san moi" de bat dau cho thue.</p></c:when>
    <c:otherwise>
        <div class="overflow-x-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl">
            <table><thead><tr><th>Ten san</th><th>Loai</th><th>Khu vuc</th><th>Gia thuong / cao diem</th><th>Duyet</th><th>Trang thai</th><th></th></tr></thead>
            <tbody><c:forEach var="f" items="${lstField}"><tr>
                <td><strong><c:out value="${f.name}"/></strong></td>
                <td>San ${f.size}</td>
                <td><c:out value="${f.district}"/> · <c:out value="${f.city}"/></td>
                <td><fmt:formatNumber value="${f.priceNormal}"/>d / <fmt:formatNumber value="${f.pricePeak}"/>d</td>
                <td>
                    <c:choose>
                        <c:when test="${f.approvalStatus == 'APPROVED'}"><span class="badge bg-emerald-100 text-emerald-800">Da duyet</span></c:when>
                        <c:when test="${f.approvalStatus == 'PENDING'}"><span class="badge bg-amber-100 text-amber-800">Cho duyet</span></c:when>
                        <c:otherwise><span class="badge bg-red-100 text-red-800">Bi tu choi</span></c:otherwise>
                    </c:choose>
                </td>
                <td>${f.status}</td>
                <td class="whitespace-nowrap">
                    <a class="text-emerald-600 mr-3" href="${pageContext.request.contextPath}/owner/fields/form?id=${f.id}">Sua</a>
                    <form action="${pageContext.request.contextPath}/owner/fields" method="post" class="inline">
                        <input type="hidden" name="fieldId" value="${f.id}">
                        <c:choose>
                            <c:when test="${f.status == 'ACTIVE'}"><input type="hidden" name="status" value="MAINTENANCE"><button class="text-amber-600">Bao tri</button></c:when>
                            <c:otherwise><input type="hidden" name="status" value="ACTIVE"><button class="text-emerald-600">Mo lai</button></c:otherwise>
                        </c:choose>
                    </form>
                </td>
            </tr></c:forEach></tbody></table>
        </div>
    </c:otherwise>
</c:choose>

<jsp:include page="../layout/footer.jsp"/>
