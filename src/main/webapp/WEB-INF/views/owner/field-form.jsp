<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-2xl mx-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl p-6">
    <h1 class="text-xl font-bold mb-1"><c:choose><c:when test="${empty field or field.id == 0}">Dang san moi cho thue</c:when><c:otherwise>Sua thong tin san</c:otherwise></c:choose></h1>
    <p class="text-sm text-zinc-500 mb-5">San moi se o trang thai cho Admin duyet truoc khi hien thi cong khai.</p>
    <form action="${pageContext.request.contextPath}/owner/fields/form" method="post" class="space-y-4">
        <input type="hidden" name="id" value="${field.id}">
        <div><label>Ten san</label><input type="text" name="name" value="<c:out value='${field.name}'/>" required placeholder="Vi du: San Bong Cau Giay 1"></div>
        <div class="grid grid-cols-2 gap-4">
            <div><label>Loai san</label>
                <select name="size" required>
                    <option value="5" <c:if test="${field.size == 5}">selected</c:if>>San 5 nguoi</option>
                    <option value="7" <c:if test="${field.size == 7}">selected</c:if>>San 7 nguoi</option>
                    <option value="11" <c:if test="${field.size == 11}">selected</c:if>>San 11 nguoi</option>
                </select>
            </div>
            <div><label>Mat san</label><input type="text" name="surface" value="<c:out value='${field.surface}'/>" placeholder="Co nhan tao"></div>
        </div>
        <div><label>Dia chi</label><input type="text" name="address" value="<c:out value='${field.address}'/>"></div>
        <div class="grid grid-cols-2 gap-4">
            <div><label>Quan / Huyen</label><input type="text" name="district" value="<c:out value='${field.district}'/>"></div>
            <div><label>Thanh pho</label><input type="text" name="city" value="<c:out value='${field.city}'/>" placeholder="Ha Noi"></div>
        </div>
        <div><label>Mo ta</label><textarea name="description" rows="3"><c:out value="${field.description}"/></textarea></div>
        <div><label>Link anh (URL)</label><input type="text" name="imageUrl" value="<c:out value='${field.imageUrl}'/>" placeholder="https://..."></div>
        <div class="grid grid-cols-2 gap-4">
            <div><label>Gia thuong (VND/gio)</label><input type="number" name="priceNormal" value="${field.priceNormal}" min="1" required placeholder="300000"></div>
            <div><label>Gia cao diem 17:00-21:00 (VND/gio)</label><input type="number" name="pricePeak" value="${field.pricePeak}" min="1" required placeholder="500000"></div>
        </div>
        <div><label>Trang thai</label>
            <select name="status">
                <option value="ACTIVE" <c:if test="${field.status == 'ACTIVE'}">selected</c:if>>Dang hoat dong</option>
                <option value="MAINTENANCE" <c:if test="${field.status == 'MAINTENANCE'}">selected</c:if>>Bao tri</option>
                <option value="INACTIVE" <c:if test="${field.status == 'INACTIVE'}">selected</c:if>>Tam ngung</option>
            </select>
        </div>
        <button class="w-full bg-emerald-600 text-white rounded-xl py-2.5">Luu san</button>
    </form>
</div>

<jsp:include page="../layout/footer.jsp"/>
