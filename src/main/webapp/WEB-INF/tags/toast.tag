<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Custom Tag: Toast thông báo góc màn hình bằng Alpine.js.
  Tự động đọc FlashUtil (đã được EncodingFilter chuyển sang request attribute success/error)
  hoặc fallback đọc trực tiếp từ sessionScope nếu chưa tiêu thụ.
--%>
<c:if test="${not empty sessionScope.flashSuccess && empty success}">
    <c:set var="success" value="${sessionScope.flashSuccess}"/>
    <c:remove var="flashSuccess" scope="session"/>
</c:if>
<c:if test="${not empty sessionScope.flashError && empty error}">
    <c:set var="error" value="${sessionScope.flashError}"/>
    <c:remove var="flashError" scope="session"/>
</c:if>

<c:if test="${not empty success || not empty error}">
    <div class="toast toast-top toast-end z-50 mt-16 max-w-md"
         x-data="{ show: true }"
         x-init="setTimeout(() => show = false, 5000)"
         x-show="show"
         x-transition.duration.250ms
         x-cloak>
        <c:if test="${not empty error}">
            <div role="alert" class="alert alert-error shadow-lg border border-error/30">
                <i data-lucide="circle-alert" class="w-5 h-5 shrink-0"></i>
                <span class="text-sm font-medium"><c:out value="${error}"/></span>
                <button type="button" class="btn btn-ghost btn-xs btn-square" @click="show = false" aria-label="Đóng thông báo">
                    <i data-lucide="x" class="w-4 h-4"></i>
                </button>
            </div>
        </c:if>
        <c:if test="${not empty success}">
            <div role="alert" class="alert alert-success shadow-lg border border-success/30">
                <i data-lucide="circle-check" class="w-5 h-5 shrink-0"></i>
                <span class="text-sm font-medium"><c:out value="${success}"/></span>
                <button type="button" class="btn btn-ghost btn-xs btn-square" @click="show = false" aria-label="Đóng thông báo">
                    <i data-lucide="x" class="w-4 h-4"></i>
                </button>
            </div>
        </c:if>
    </div>
</c:if>
