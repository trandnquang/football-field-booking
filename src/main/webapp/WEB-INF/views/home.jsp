<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="layout/header.jsp"/>

<section class="text-center py-8">
    <h1 class="text-3xl md:text-4xl font-bold">Tim san trong that, dat trong 30 giay</h1>
    <p class="mt-3 text-zinc-500 dark:text-zinc-400">San bong da 5 / 7 / 11 nguoi. Gia minh bach theo khung gio, khong lo trung lich.</p>
    <form action="${pageContext.request.contextPath}/fields" method="get" class="mt-6 flex flex-col md:flex-row gap-3 max-w-2xl mx-auto">
        <input type="text" name="keyword" placeholder="Ten san, quan, dia chi...">
        <select name="size">
            <option value="">Tat ca loai san</option>
            <option value="5">San 5 nguoi</option>
            <option value="7">San 7 nguoi</option>
            <option value="11">San 11 nguoi</option>
        </select>
        <button class="bg-emerald-600 text-white rounded-xl px-6 py-2 whitespace-nowrap">Tim san</button>
    </form>
</section>

<h2 class="text-xl font-bold mb-4">San noi bat</h2>
<c:choose>
    <c:when test="${empty lstField}">
        <p class="text-zinc-500">Chua co san nao duoc duyet. Hay dang nhap bang tai khoan Admin de duyet san mau.</p>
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
                        <p class="text-sm text-zinc-500 dark:text-zinc-400"><c:out value="${f.district}"/> · <c:out value="${f.city}"/></p>
                        <p class="mt-2 text-sm">Thuong <strong><fmt:formatNumber value="${f.priceNormal}"/>d/gio</strong> · Cao diem <strong><fmt:formatNumber value="${f.pricePeak}"/>d/gio</strong></p>
                    </div>
                </a>
            </c:forEach>
        </div>
    </c:otherwise>
</c:choose>

<section class="grid md:grid-cols-3 gap-4 mt-10 text-center">
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5">
        <h3 class="font-bold">1. Xem lich trong</h3>
        <p class="text-sm text-zinc-500 mt-1">Timeline tung san theo ngay, biet ro gia tung khung gio.</p>
    </div>
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5">
        <h3 class="font-bold">2. Dat theo buoc 30 phut</h3>
        <p class="text-sm text-zinc-500 mt-1">He thong chong trung lich va tinh tien tu dong.</p>
    </div>
    <div class="border border-zinc-200 dark:border-zinc-800 rounded-2xl p-5">
        <h3 class="font-bold">3. Xac nhan giu cho</h3>
        <p class="text-sm text-zinc-500 mt-1">Thanh toan gia lap o ban MVP, SePay Sandbox o ban sau.</p>
    </div>
</section>

<jsp:include page="layout/footer.jsp"/>
