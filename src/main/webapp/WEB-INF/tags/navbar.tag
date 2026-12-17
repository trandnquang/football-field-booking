<%@ tag pageEncoding="UTF-8" body-content="empty" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%--
  Custom Tag: Thanh điều hướng (Navbar) phong cách Stadium Matchday.
  Tự động hiển thị menu theo vai trò: Guest / CUSTOMER / OWNER / ADMIN
  và badge số thông báo chưa đọc (unreadNotificationCount).
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="reqUri" value="${not empty requestScope['jakarta.servlet.forward.request_uri'] ? requestScope['jakarta.servlet.forward.request_uri'] : pageContext.request.requestURI}"/>
<c:set var="isHome" value="${fn:endsWith(reqUri, '/home') || reqUri == ctx || reqUri == ctx.concat('/')}"/>
<c:set var="isFields" value="${fn:contains(reqUri, '/fields') && !fn:contains(reqUri, '/owner/')}"/>
<c:set var="isFieldForm" value="${fn:contains(reqUri, '/owner/fields/form')}"/>
<c:set var="isMyBookings" value="${fn:contains(reqUri, '/my-bookings') || fn:contains(reqUri, '/booking/') || fn:contains(reqUri, '/payment')}"/>
<c:set var="isOwner" value="${fn:contains(reqUri, '/owner/') && !isFieldForm}"/>
<c:set var="isAdmin" value="${fn:contains(reqUri, '/admin/')}"/>

<header class="sticky top-0 z-40 bg-[#0B1220]/95 backdrop-blur-md text-slate-100 border-b border-white/10 shadow-md"
        x-data="{ mobileOpen: false, userOpen: false }">
    <div class="mx-auto max-w-7xl px-4 lg:px-8 h-16 flex items-center justify-between gap-3">
        <%-- Left: Mobile menu toggle + Brand crest --%>
        <div class="flex items-center gap-2.5">
            <button type="button"
                    @click="mobileOpen = !mobileOpen"
                    class="lg:hidden inline-flex items-center justify-center w-10 h-10 rounded-lg text-slate-200 hover:bg-white/10 transition-colors"
                    aria-label="Mở menu">
                <i data-lucide="menu" class="w-5 h-5"></i>
            </button>

            <a href="${ctx}/home" class="flex items-center gap-2.5 group">
                <span class="w-9 h-9 rounded-lg bg-gradient-to-br from-[#16A34A] to-[#064E3B] border border-emerald-400/40 shadow-sm flex items-center justify-center text-white group-hover:scale-105 transition-transform">
                    <i data-lucide="shield" class="w-5 h-5"></i>
                </span>
                <span class="font-display text-2xl font-extrabold tracking-wide uppercase leading-none text-white">
                    Kèo <span class="text-[#22C55E]">Sân</span>
                </span>
            </a>
        </div>

        <%-- Center: Desktop Navigation --%>
        <nav class="hidden lg:flex items-center gap-1 h-full" aria-label="Điều hướng chính">
            <a href="${ctx}/home"
               class="relative h-full px-3.5 inline-flex items-center text-sm font-semibold transition-colors ${isHome ? 'text-white' : 'text-slate-300 hover:text-white'}">
                Trang chủ
                <c:if test="${isHome}">
                    <span class="absolute bottom-0 inset-x-3 h-[3px] rounded-t-full bg-[#22C55E]"></span>
                </c:if>
            </a>
            <a href="${ctx}/fields"
               class="relative h-full px-3.5 inline-flex items-center text-sm font-semibold transition-colors ${isFields ? 'text-white' : 'text-slate-300 hover:text-white'}">
                Tìm sân
                <c:if test="${isFields}">
                    <span class="absolute bottom-0 inset-x-3 h-[3px] rounded-t-full bg-[#22C55E]"></span>
                </c:if>
            </a>
            <c:if test="${not empty sessionScope.currentUser}">
                <a href="${ctx}/my-bookings"
                   class="relative h-full px-3.5 inline-flex items-center text-sm font-semibold transition-colors ${isMyBookings ? 'text-white' : 'text-slate-300 hover:text-white'}">
                    Lịch của tôi
                    <c:if test="${isMyBookings}">
                        <span class="absolute bottom-0 inset-x-3 h-[3px] rounded-t-full bg-[#22C55E]"></span>
                    </c:if>
                </a>
            </c:if>
            <c:if test="${sessionScope.currentUser.role == 'OWNER' || sessionScope.currentUser.role == 'ADMIN'}">
                <a href="${ctx}/owner/dashboard"
                   class="relative h-full px-3.5 inline-flex items-center text-sm font-semibold transition-colors ${isOwner ? 'text-white' : 'text-slate-300 hover:text-white'}">
                    Kênh chủ sân
                    <c:if test="${isOwner}">
                        <span class="absolute bottom-0 inset-x-3 h-[3px] rounded-t-full bg-[#22C55E]"></span>
                    </c:if>
                </a>
            </c:if>
            <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                <a href="${ctx}/admin/dashboard"
                   class="relative h-full px-3.5 inline-flex items-center text-sm font-semibold transition-colors ${isAdmin ? 'text-white' : 'text-slate-300 hover:text-white'}">
                    Quản trị
                    <c:if test="${isAdmin}">
                        <span class="absolute bottom-0 inset-x-3 h-[3px] rounded-t-full bg-[#22C55E]"></span>
                    </c:if>
                </a>
            </c:if>
        </nav>

        <%-- Right: Owner CTA, Theme toggle, Notifications & Auth --%>
        <div class="flex items-center gap-2">
            <a href="${ctx}/owner/fields/form"
               class="hidden md:inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-bold uppercase tracking-wide border transition-colors ${isFieldForm ? 'bg-[#16A34A] text-white border-[#22C55E]' : 'bg-white/5 text-emerald-300 border-emerald-500/40 hover:bg-emerald-500/15 hover:text-white'}">
                <i data-lucide="plus-circle" class="w-4 h-4"></i>
                <span>Đăng sân cho thuê</span>
            </a>

            <button id="themeToggle" type="button"
                    class="inline-flex items-center justify-center w-9 h-9 rounded-lg text-slate-300 hover:text-white hover:bg-white/10 transition-colors"
                    aria-label="Đổi giao diện sáng/tối" title="Đổi giao diện sáng/tối">
                <i data-lucide="moon" data-theme-icon="moon" class="w-4 h-4"></i>
                <i data-lucide="sun" data-theme-icon="sun" class="w-4 h-4 hidden"></i>
            </button>

            <c:choose>
                <c:when test="${empty sessionScope.currentUser}">
                    <a href="${ctx}/login"
                       class="px-3 py-2 rounded-lg text-sm font-semibold text-slate-200 hover:text-white hover:bg-white/10 transition-colors">
                        Đăng nhập
                    </a>
                    <a href="${ctx}/register"
                       class="ks-btn ks-btn-primary ks-btn-sm">
                        Đăng ký
                    </a>
                </c:when>
                <c:otherwise>
                    <a href="${ctx}/notifications"
                       class="relative inline-flex items-center justify-center w-9 h-9 rounded-lg text-slate-300 hover:text-white hover:bg-white/10 transition-colors"
                       aria-label="Thông báo" title="Thông báo">
                        <i data-lucide="bell" class="w-4 h-4"></i>
                        <c:if test="${unreadNotificationCount > 0}">
                            <span class="absolute -top-0.5 -right-0.5 min-w-[1.1rem] h-[1.1rem] px-1 rounded-full bg-[#F97316] text-white text-[10px] font-bold ks-num flex items-center justify-center ring-2 ring-[#0B1220]">
                                ${unreadNotificationCount > 9 ? '9+' : unreadNotificationCount}
                            </span>
                        </c:if>
                    </a>

                    <div class="relative" @click.outside="userOpen = false">
                        <button type="button"
                                @click="userOpen = !userOpen"
                                class="inline-flex items-center gap-2 pl-1.5 pr-2.5 py-1 rounded-lg bg-white/5 hover:bg-white/10 border border-white/10 transition-colors">
                            <span class="w-7 h-7 rounded-md bg-[#16A34A] text-white font-display font-bold text-sm flex items-center justify-center uppercase">
                                ${sessionScope.currentUser.fullName.substring(0,1)}
                            </span>
                            <span class="hidden sm:inline max-w-28 truncate text-sm font-medium text-white">
                                <c:out value="${sessionScope.currentUser.fullName}"/>
                            </span>
                            <i data-lucide="chevron-down" class="w-4 h-4 text-slate-400"></i>
                        </button>

                        <div x-show="userOpen" x-transition.opacity.duration.150ms x-cloak
                             class="absolute right-0 mt-2 w-60 rounded-xl bg-[var(--ks-surface)] text-[var(--ks-text)] border border-[var(--ks-border)] shadow-xl py-1.5 z-50">
                            <div class="px-3.5 py-2 border-b border-[var(--ks-border)]">
                                <div class="text-xs text-[var(--ks-text-muted)]">Xin chào</div>
                                <div class="text-sm font-bold truncate"><c:out value="${sessionScope.currentUser.fullName}"/></div>
                            </div>
                            <a href="${ctx}/my-bookings" class="flex items-center gap-2.5 px-3.5 py-2 text-sm hover:bg-[var(--ks-surface-alt)]">
                                <i data-lucide="calendar-check" class="w-4 h-4 text-[#16A34A]"></i> Lịch của tôi
                            </a>
                            <a href="${ctx}/notifications" class="flex items-center justify-between px-3.5 py-2 text-sm hover:bg-[var(--ks-surface-alt)]">
                                <span class="flex items-center gap-2.5"><i data-lucide="bell" class="w-4 h-4 text-[#16A34A]"></i> Thông báo</span>
                                <c:if test="${unreadNotificationCount > 0}">
                                    <span class="ks-pill ks-pill-peak ks-num">${unreadNotificationCount}</span>
                                </c:if>
                            </a>
                            <a href="${ctx}/profile" class="flex items-center gap-2.5 px-3.5 py-2 text-sm hover:bg-[var(--ks-surface-alt)]">
                                <i data-lucide="user-round" class="w-4 h-4 text-[#16A34A]"></i> Hồ sơ cá nhân
                            </a>
                            <a href="${ctx}/owner/fields/form" class="flex items-center gap-2.5 px-3.5 py-2 text-sm hover:bg-[var(--ks-surface-alt)] md:hidden">
                                <i data-lucide="plus-circle" class="w-4 h-4 text-[#16A34A]"></i> Đăng sân cho thuê
                            </a>
                            <c:if test="${sessionScope.currentUser.role == 'OWNER' || sessionScope.currentUser.role == 'ADMIN'}">
                                <a href="${ctx}/owner/dashboard" class="flex items-center gap-2.5 px-3.5 py-2 text-sm hover:bg-[var(--ks-surface-alt)]">
                                    <i data-lucide="layout-dashboard" class="w-4 h-4 text-[#16A34A]"></i> Kênh chủ sân
                                </a>
                            </c:if>
                            <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                                <a href="${ctx}/admin/dashboard" class="flex items-center gap-2.5 px-3.5 py-2 text-sm hover:bg-[var(--ks-surface-alt)]">
                                    <i data-lucide="shield-check" class="w-4 h-4 text-[#F97316]"></i> Quản trị hệ thống
                                </a>
                            </c:if>
                            <div class="my-1 border-t border-[var(--ks-border)]"></div>
                            <a href="${ctx}/logout" class="flex items-center gap-2.5 px-3.5 py-2 text-sm text-red-600 dark:text-red-400 hover:bg-red-500/10">
                                <i data-lucide="log-out" class="w-4 h-4"></i> Đăng xuất
                            </a>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <%-- Mobile Navigation Panel --%>
    <div x-show="mobileOpen" x-transition.opacity.duration.150ms x-cloak
         class="lg:hidden border-t border-white/10 bg-[#0B1220] px-4 py-3 space-y-1">
        <a href="${ctx}/home" class="block px-3 py-2 rounded-lg text-sm font-semibold ${isHome ? 'bg-[#16A34A] text-white' : 'text-slate-200 hover:bg-white/10'}">Trang chủ</a>
        <a href="${ctx}/fields" class="block px-3 py-2 rounded-lg text-sm font-semibold ${isFields ? 'bg-[#16A34A] text-white' : 'text-slate-200 hover:bg-white/10'}">Tìm sân</a>
        <a href="${ctx}/owner/fields/form" class="block px-3 py-2 rounded-lg text-sm font-semibold ${isFieldForm ? 'bg-[#16A34A] text-white' : 'text-emerald-300 hover:bg-white/10'}">Đăng sân cho thuê</a>
        <c:if test="${not empty sessionScope.currentUser}">
            <a href="${ctx}/my-bookings" class="block px-3 py-2 rounded-lg text-sm font-semibold ${isMyBookings ? 'bg-[#16A34A] text-white' : 'text-slate-200 hover:bg-white/10'}">Lịch của tôi</a>
            <c:if test="${sessionScope.currentUser.role == 'OWNER' || sessionScope.currentUser.role == 'ADMIN'}">
                <a href="${ctx}/owner/dashboard" class="block px-3 py-2 rounded-lg text-sm font-semibold ${isOwner ? 'bg-[#16A34A] text-white' : 'text-slate-200 hover:bg-white/10'}">Kênh chủ sân</a>
            </c:if>
            <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                <a href="${ctx}/admin/dashboard" class="block px-3 py-2 rounded-lg text-sm font-semibold ${isAdmin ? 'bg-[#16A34A] text-white' : 'text-slate-200 hover:bg-white/10'}">Quản trị</a>
            </c:if>
        </c:if>
    </div>
</header>
