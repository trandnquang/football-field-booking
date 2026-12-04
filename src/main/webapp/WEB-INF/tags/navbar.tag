<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%--
  Custom Tag: Thanh điều hướng (Navbar) dùng chung cho Kèo Sân.
  Tự động hiển thị menu theo vai trò: Guest / CUSTOMER / OWNER / ADMIN
  và badge số thông báo chưa đọc (unreadNotificationCount).
--%>
<header class="navbar bg-base-100 border-b border-base-300 sticky top-0 z-40 px-4 lg:px-8">
    <div class="navbar-start">
        <div class="dropdown lg:hidden" x-data="{open:false}">
            <button type="button" class="btn btn-ghost btn-square" @click="open = !open" aria-label="Mở menu">
                <i data-lucide="menu" class="w-5 h-5"></i>
            </button>
            <ul x-show="open" @click.outside="open = false" x-cloak
                class="menu dropdown-content bg-base-100 border border-base-300 rounded-box z-50 mt-3 w-60 p-2 shadow-lg">
                <li><a href="${pageContext.request.contextPath}/home">Trang chủ</a></li>
                <li><a href="${pageContext.request.contextPath}/fields">Tìm sân</a></li>
                <li><a href="${pageContext.request.contextPath}/owner/fields/form">Đăng sân cho thuê</a></li>
                <c:if test="${not empty sessionScope.currentUser}">
                    <li><a href="${pageContext.request.contextPath}/my-bookings">Lịch của tôi</a></li>
                    <c:if test="${sessionScope.currentUser.role == 'OWNER' || sessionScope.currentUser.role == 'ADMIN'}">
                        <li><a href="${pageContext.request.contextPath}/owner/dashboard">Kênh chủ sân</a></li>
                    </c:if>
                    <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                        <li><a href="${pageContext.request.contextPath}/admin/dashboard">Quản trị</a></li>
                    </c:if>
                </c:if>
            </ul>
        </div>
        <a href="${pageContext.request.contextPath}/home" class="flex items-center gap-2 text-xl font-extrabold tracking-tight">
            <span class="bg-primary text-primary-content rounded-lg p-1.5 inline-flex">
                <i data-lucide="volleyball" class="w-5 h-5"></i>
            </span>
            Kèo&nbsp;<span class="text-primary">Sân</span>
        </a>
    </div>

    <div class="navbar-center hidden lg:flex">
        <ul class="menu menu-horizontal px-1 font-medium gap-1">
            <li><a href="${pageContext.request.contextPath}/home">Trang chủ</a></li>
            <li><a href="${pageContext.request.contextPath}/fields">Tìm sân</a></li>
            <li><a href="${pageContext.request.contextPath}/owner/fields/form">Đăng sân cho thuê</a></li>
            <c:if test="${not empty sessionScope.currentUser}">
                <li><a href="${pageContext.request.contextPath}/my-bookings">Lịch của tôi</a></li>
            </c:if>
            <c:if test="${sessionScope.currentUser.role == 'OWNER' || sessionScope.currentUser.role == 'ADMIN'}">
                <li><a href="${pageContext.request.contextPath}/owner/dashboard">Kênh chủ sân</a></li>
            </c:if>
            <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                <li><a href="${pageContext.request.contextPath}/admin/dashboard">Quản trị</a></li>
            </c:if>
        </ul>
    </div>

    <div class="navbar-end gap-1.5">
        <button id="themeToggle" type="button" class="btn btn-ghost btn-square" aria-label="Đổi giao diện sáng/tối" title="Đổi giao diện sáng/tối">
            <i data-lucide="moon" class="w-5 h-5"></i>
        </button>
        <c:choose>
            <c:when test="${empty sessionScope.currentUser}">
                <a href="${pageContext.request.contextPath}/login" class="btn btn-ghost">Đăng nhập</a>
                <a href="${pageContext.request.contextPath}/register" class="btn btn-primary">Đăng ký</a>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/notifications" class="btn btn-ghost btn-square indicator" aria-label="Thông báo" title="Thông báo">
                    <i data-lucide="bell" class="w-5 h-5"></i>
                    <c:if test="${unreadNotificationCount > 0}">
                        <span class="badge badge-xs badge-accent indicator-item font-bold">
                            ${unreadNotificationCount > 9 ? '9+' : unreadNotificationCount}
                        </span>
                    </c:if>
                </a>
                <div class="dropdown dropdown-end" x-data="{open:false}">
                    <button type="button" class="btn btn-ghost" @click="open = !open">
                        <span class="avatar placeholder">
                            <span class="bg-primary text-primary-content w-8 rounded-full">
                                <span class="text-sm font-bold">${sessionScope.currentUser.fullName.substring(0,1)}</span>
                            </span>
                        </span>
                        <span class="hidden sm:inline max-w-32 truncate"><c:out value="${sessionScope.currentUser.fullName}"/></span>
                        <i data-lucide="chevron-down" class="w-4 h-4"></i>
                    </button>
                    <ul x-show="open" @click.outside="open = false" x-cloak
                        class="menu dropdown-content bg-base-100 border border-base-300 rounded-box z-50 mt-3 w-60 p-2 shadow-lg">
                        <li class="menu-title">Xin chào, <c:out value="${sessionScope.currentUser.fullName}"/></li>
                        <li><a href="${pageContext.request.contextPath}/my-bookings"><i data-lucide="calendar-check" class="w-4 h-4"></i> Lịch của tôi</a></li>
                        <li>
                            <a href="${pageContext.request.contextPath}/notifications" class="justify-between">
                                <span class="flex items-center gap-2"><i data-lucide="bell" class="w-4 h-4"></i> Thông báo</span>
                                <c:if test="${unreadNotificationCount > 0}">
                                    <span class="badge badge-accent badge-sm">${unreadNotificationCount}</span>
                                </c:if>
                            </a>
                        </li>
                        <li><a href="${pageContext.request.contextPath}/profile"><i data-lucide="user-round" class="w-4 h-4"></i> Hồ sơ cá nhân</a></li>
                        <c:if test="${sessionScope.currentUser.role == 'OWNER' || sessionScope.currentUser.role == 'ADMIN'}">
                            <li><a href="${pageContext.request.contextPath}/owner/dashboard"><i data-lucide="layout-dashboard" class="w-4 h-4"></i> Kênh chủ sân</a></li>
                        </c:if>
                        <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                            <li><a href="${pageContext.request.contextPath}/admin/dashboard"><i data-lucide="shield-check" class="w-4 h-4"></i> Quản trị</a></li>
                        </c:if>
                        <li><a href="${pageContext.request.contextPath}/logout"><i data-lucide="log-out" class="w-4 h-4"></i> Đăng xuất</a></li>
                    </ul>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</header>
