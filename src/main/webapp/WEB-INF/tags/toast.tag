<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Custom Tag: Toast thông báo góc phải màn hình với thanh tiến trình đếm ngược.
  Đọc FlashUtil (request attribute success/error) hoặc fallback sessionScope.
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
    <div class="fixed top-20 right-4 z-50 w-[min(92vw,26rem)] space-y-2.5"
         x-data="{ show: true }"
         x-init="setTimeout(() => show = false, 5000)"
         x-show="show"
         x-transition:enter="transition ease-out duration-200"
         x-transition:enter-start="opacity-0 translate-y-2"
         x-transition:enter-end="opacity-100 translate-y-0"
         x-transition:leave="transition ease-in duration-150"
         x-transition:leave-start="opacity-100"
         x-transition:leave-end="opacity-0"
         x-cloak>
        <c:if test="${not empty error}">
            <div role="alert" class="ks-card border-l-4 border-l-[#DC2626] overflow-hidden shadow-xl">
                <div class="flex items-start gap-3 p-3.5">
                    <span class="w-8 h-8 rounded-lg bg-red-500/15 text-[#DC2626] flex items-center justify-center shrink-0">
                        <i data-lucide="circle-alert" class="w-5 h-5"></i>
                    </span>
                    <div class="flex-1 min-w-0 pt-0.5">
                        <div class="text-xs font-bold uppercase tracking-wider text-[#DC2626]">Thông báo lỗi</div>
                        <div class="text-sm font-medium mt-0.5"><c:out value="${error}"/></div>
                    </div>
                    <button type="button" @click="show = false"
                            class="text-[var(--ks-text-muted)] hover:text-[var(--ks-text)] p-1 rounded-md" aria-label="Đóng thông báo">
                        <i data-lucide="x" class="w-4 h-4"></i>
                    </button>
                </div>
                <div class="h-1 bg-red-500/15">
                    <div class="h-full bg-[#DC2626] ks-toast-progress"></div>
                </div>
            </div>
        </c:if>
        <c:if test="${not empty success}">
            <div role="alert" class="ks-card border-l-4 border-l-[#16A34A] overflow-hidden shadow-xl">
                <div class="flex items-start gap-3 p-3.5">
                    <span class="w-8 h-8 rounded-lg bg-emerald-500/15 text-[#16A34A] flex items-center justify-center shrink-0">
                        <i data-lucide="circle-check" class="w-5 h-5"></i>
                    </span>
                    <div class="flex-1 min-w-0 pt-0.5">
                        <div class="text-xs font-bold uppercase tracking-wider text-[#16A34A]">Thành công</div>
                        <div class="text-sm font-medium mt-0.5"><c:out value="${success}"/></div>
                    </div>
                    <button type="button" @click="show = false"
                            class="text-[var(--ks-text-muted)] hover:text-[var(--ks-text)] p-1 rounded-md" aria-label="Đóng thông báo">
                        <i data-lucide="x" class="w-4 h-4"></i>
                    </button>
                </div>
                <div class="h-1 bg-emerald-500/15">
                    <div class="h-full bg-[#16A34A] ks-toast-progress"></div>
                </div>
            </div>
        </c:if>
    </div>
</c:if>
