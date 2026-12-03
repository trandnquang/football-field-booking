<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<div class="grid md:grid-cols-2 gap-6">
    <div>
        <c:choose>
            <c:when test="${not empty field.imageUrl}"><img src="${field.imageUrl}" alt="${field.name}" class="rounded-2xl w-full h-64 object-cover"></c:when>
            <c:otherwise><div class="rounded-2xl h-64 bg-emerald-100 dark:bg-emerald-950 flex items-center justify-center text-6xl">⚽</div></c:otherwise>
        </c:choose>
        <h1 class="text-2xl font-bold mt-4"><c:out value="${field.name}"/></h1>
        <p class="text-zinc-500 dark:text-zinc-400"><c:out value="${field.address}"/> · <c:out value="${field.district}"/> · <c:out value="${field.city}"/></p>
        <p class="mt-3"><c:out value="${field.description}"/></p>
        <ul class="mt-4 space-y-1 text-sm">
            <li>Loai san: <strong>San ${field.size} nguoi</strong></li>
            <li>Mat san: <strong><c:out value="${field.surface}"/></strong></li>
            <li>Chu san: <strong><c:out value="${field.ownerName}"/></strong></li>
            <li>Gia thuong: <strong><fmt:formatNumber value="${field.priceNormal}"/>d/gio</strong></li>
            <li>Gia cao diem (17:00-21:00): <strong><fmt:formatNumber value="${field.pricePeak}"/>d/gio</strong></li>
        </ul>
        <a href="${pageContext.request.contextPath}/booking/create?fieldId=${field.id}" class="inline-block mt-5 bg-emerald-600 text-white rounded-xl px-6 py-2.5">Dat san nay</a>
    </div>
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5 h-fit">
        <h2 class="font-bold mb-3">Lich da dat ngay ${date}</h2>
        <form action="${pageContext.request.contextPath}/fields/detail" method="get" class="flex gap-2 mb-4">
            <input type="hidden" name="id" value="${field.id}">
            <input type="date" name="date" value="${date}">
            <button class="bg-zinc-900 dark:bg-white dark:text-zinc-900 text-white rounded-xl px-4 whitespace-nowrap">Xem</button>
        </form>
        <c:choose>
            <c:when test="${empty lstBooked}">
                <p class="text-emerald-600 font-medium">Ngay nay san con trong toan bo. Chon gio va dat ngay.</p>
            </c:when>
            <c:otherwise>
                <ul class="space-y-2">
                    <c:forEach var="b" items="${lstBooked}">
                        <li class="slot-booked border border-zinc-200 dark:border-zinc-800 rounded-xl px-3 py-2">
                            ${b.startTime.toString().substring(0,5)} - ${b.endTime.toString().substring(0,5)} · Da co nguoi dat
                        </li>
                    </c:forEach>
                </ul>
                <p class="text-sm text-zinc-500 mt-3">Cac khung gio con lai van dat duoc theo buoc 30 phut.</p>
            </c:otherwise>
        </c:choose>
    </div>
</div>

<jsp:include page="../layout/footer.jsp"/>
