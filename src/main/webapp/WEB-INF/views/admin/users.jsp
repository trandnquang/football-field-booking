<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-2xl font-bold mb-4">Quan ly nguoi dung</h1>
<div class="overflow-x-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl">
    <table><thead><tr><th>Ho ten</th><th>Email</th><th>SDT</th><th>Vai tro</th><th>Trang thai</th><th></th></tr></thead>
    <tbody><c:forEach var="u" items="${lstUser}"><tr>
        <td><c:out value="${u.fullName}"/></td><td><c:out value="${u.email}"/></td><td><c:out value="${u.phone}"/></td>
        <td>${u.role}</td><td>${u.status}</td>
        <td>
            <form action="${pageContext.request.contextPath}/admin/users" method="post">
                <input type="hidden" name="userId" value="${u.id}">
                <c:choose>
                    <c:when test="${u.status == 'ACTIVE'}"><input type="hidden" name="status" value="LOCKED"><button class="text-red-600">Khoa</button></c:when>
                    <c:otherwise><input type="hidden" name="status" value="ACTIVE"><button class="text-emerald-600">Mo khoa</button></c:otherwise>
                </c:choose>
            </form>
        </td>
    </tr></c:forEach></tbody></table>
</div>

<jsp:include page="../layout/footer.jsp"/>
