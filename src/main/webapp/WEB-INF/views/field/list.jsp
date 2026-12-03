<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<h1 class="text-2xl font-bold mb-4">Danh sach san bong</h1>
<form action="${pageContext.request.contextPath}/fields" method="get" class="grid md:grid-cols-4 gap-3 mb-6">
    <input type="text" name="keyword" value="<c:out value='${keyword}'/>" placeholder="Tim theo ten, quan, dia chi">
    <select name="size">
        <option value="">Tat ca loai san</option>
        <option value="5" <c:if test="${size == '5'}">selected</c:if>>San 5 nguoi</option>
        <option value="7" <c:if test="${size == '7'}">selected</c:if>>San 7 nguoi</option>
        <option value="11" <c:if test="${size == '11'}">selected</c:if>>San 11 nguoi</option>
    </select>
    <select name="city">
        <option value="">Tat ca thanh pho</option>
        <option value="Ha Noi" <c:if test="${city == 'Ha Noi'}">selected</c:if>>Ha Noi</option>
        <option value="Ho Chi Minh" <c:if test="${city == 'Ho Chi Minh'}">selected</c:if>>Ho Chi Minh</option>
        <option value="Da Nang" <c:if test="${city == 'Da Nang'}">selected</c:if>>Da Nang</option>
    </select>
    <button class="bg-emerald-600 text-white rounded-xl px-6 py-2">Loc san</button>
</form>

<c:choose>
    <c:when test="${empty lstField}">
        <p class="text-zinc-500">Khong tim thay san phu hop. Thu doi tu khoa hoac bo loc.</p>
    </c:when>
    <c:otherwise>
        <div class="grid md:grid-cols-3 gap-4">
            <c:forEach var="f" items="${lstField}">
                <a href="${pageContext.request.contextPath}/fields/detail?id=${f.id}" class="border border-zinc-200 dark:border-zinc-800 rounded-2xl overflow-hidden hover:shadow-lg transition block">
                    <c:choose>
                        <c:when test="${not empty f.imageUrl}"><img src="${f.imageUrl}" alt="${f.name}" class="h-40 w-full object-cover"></c:when>
                        <c:otherwise><div class="h-40 bg-emerald-100 dark:bg-emerald-950 flex items-center justify-center text-4xl">⚽</div></c:otherwise>
                    </c:choose>
                    <div class="p-4">
                        <span class="badge bg-emerald-100 text-emerald-800 dark:bg-emerald-900 dark:text-emerald-200">San ${f.size} nguoi</span>
                        <h3 class="font-bold mt-2"><c:out value="${f.name}"/></h3>
                        <p class="text-sm text-zinc-500 dark:text-zinc-400"><c:out value="${f.address}"/> · <c:out value="${f.district}"/> · <c:out value="${f.city}"/></p>
                        <p class="text-sm text-zinc-500 dark:text-zinc-400">Mat san: <c:out value="${f.surface}"/></p>
                        <p class="mt-2 text-sm">Thuong <strong><fmt:formatNumber value="${f.priceNormal}"/>d/gio</strong> · Cao diem <strong><fmt:formatNumber value="${f.pricePeak}"/>d/gio</strong></p>
                    </div>
                </a>
            </c:forEach>
        </div>
    </c:otherwise>
</c:choose>

<jsp:include page="../layout/footer.jsp"/>
