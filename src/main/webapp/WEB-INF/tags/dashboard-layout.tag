<%@ tag pageEncoding="UTF-8" body-content="scriptless" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ attribute name="section" required="true" type="java.lang.String" %>
<%@ attribute name="active" required="false" type="java.lang.String" %>
<%--
  Custom Tag: Tactical Operations Console Layout cho Kênh Chủ sân (/owner/*) và Quản trị (/admin/*).
  - Sidebar tối #0B1220 cố định trên desktop, drawer trượt mượt trên mobile (Alpine.js)
  - Tích hợp Chart.js 4.6.3 cho biểu đồ thống kê dữ liệu thật
--%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!DOCTYPE html>
<html lang="vi" data-theme="keosan-light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${title}"/> | Kèo Sân</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700;800&family=Be+Vietnam+Pro:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flowbite@5.0.0/dist/flowbite.min.css">
    <link rel="stylesheet" href="${ctx}/assets/css/tailwind.css">
    <link rel="stylesheet" href="${ctx}/assets/css/keosan-theme.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.6.3/dist/chart.umd.min.js"></script>
    <script>
        (function () {
            var saved = localStorage.getItem('keosan-theme');
            if (saved === 'keosan') { saved = 'keosan-light'; }
            if (saved === 'keosan-dark') {
                document.documentElement.setAttribute('data-theme', 'keosan-dark');
                document.documentElement.classList.add('dark');
            } else {
                document.documentElement.setAttribute('data-theme', 'keosan-light');
                document.documentElement.classList.remove('dark');
            }
        })();
    </script>
</head>
<body class="min-h-screen flex flex-col ks-surface-grid antialiased">

<t:navbar/>
<t:toast/>

<div class="flex-1 flex relative" x-data="{ sidebarOpen: false }">
    <%-- Mobile backdrop --%>
    <div x-show="sidebarOpen" x-transition.opacity x-cloak
         @click="sidebarOpen = false"
         class="fixed inset-0 z-30 bg-[#0B1220]/70 backdrop-blur-sm lg:hidden"></div>

    <%-- Sidebar Tactical Operations (#0B1220) --%>
    <aside :class="sidebarOpen ? 'translate-x-0' : '-translate-x-full lg:translate-x-0'"
           class="fixed lg:sticky top-16 left-0 z-30 w-64 h-[calc(100vh-4rem)] shrink-0 bg-[#0B1220] text-slate-200 border-r border-white/10 flex flex-col transition-transform duration-200 ease-out overflow-y-auto">
        <div class="px-4 py-4 border-b border-white/10 flex items-center justify-between">
            <div>
                <div class="text-[11px] font-bold uppercase tracking-widest text-[#22C55E]">
                    ${section == 'admin' ? 'System Control' : 'Field Operations'}
                </div>
                <div class="font-display text-lg font-extrabold uppercase tracking-wide text-white">
                    ${section == 'admin' ? 'Quản trị Kèo Sân' : 'Kênh Chủ sân'}
                </div>
            </div>
            <button type="button" @click="sidebarOpen = false"
                    class="lg:hidden p-1.5 rounded-lg text-slate-400 hover:text-white hover:bg-white/10" aria-label="Đóng menu">
                <i data-lucide="x" class="w-4 h-4"></i>
            </button>
        </div>

        <nav class="flex-1 p-3 space-y-1" aria-label="Menu điều hành">
            <c:choose>
                <c:when test="${section == 'owner'}">
                    <a href="${ctx}/owner/dashboard"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'dashboard' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="layout-dashboard" class="w-4 h-4 shrink-0"></i>
                        <span>Tổng quan</span>
                    </a>
                    <a href="${ctx}/owner/fields"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'fields' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="map-pinned" class="w-4 h-4 shrink-0"></i>
                        <span>Sân của tôi</span>
                    </a>
                    <a href="${ctx}/owner/fields/form"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'field-form' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="plus-circle" class="w-4 h-4 shrink-0"></i>
                        <span>Đăng sân mới</span>
                    </a>
                    <a href="${ctx}/owner/bookings"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'bookings' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="calendar-days" class="w-4 h-4 shrink-0"></i>
                        <span>Lịch đặt &amp; Khóa sân</span>
                    </a>
                    <a href="${ctx}/owner/reviews"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'reviews' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="message-square-heart" class="w-4 h-4 shrink-0"></i>
                        <span>Đánh giá &amp; Trả lời</span>
                    </a>
                </c:when>
                <c:otherwise>
                    <a href="${ctx}/admin/dashboard"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'dashboard' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="shield-check" class="w-4 h-4 shrink-0"></i>
                        <span>Tổng quan</span>
                    </a>
                    <a href="${ctx}/admin/fields"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'fields' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="badge-check" class="w-4 h-4 shrink-0"></i>
                        <span>Duyệt &amp; Quản lý sân</span>
                    </a>
                    <a href="${ctx}/admin/users"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'users' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="users" class="w-4 h-4 shrink-0"></i>
                        <span>Người dùng</span>
                    </a>
                    <a href="${ctx}/admin/bookings"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'bookings' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="calendar-days" class="w-4 h-4 shrink-0"></i>
                        <span>Toàn bộ lịch đặt</span>
                    </a>
                    <a href="${ctx}/admin/reviews"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'reviews' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="message-square-heart" class="w-4 h-4 shrink-0"></i>
                        <span>Kiểm duyệt đánh giá</span>
                    </a>
                    <a href="${ctx}/admin/chat-logs"
                       class="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-semibold transition-colors ${active == 'chat-logs' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-slate-300 hover:bg-white/10 hover:text-white'}">
                        <i data-lucide="bot" class="w-4 h-4 shrink-0"></i>
                        <span>Nhật ký Chatbot &amp; Email</span>
                    </a>
                </c:otherwise>
            </c:choose>
        </nav>

        <div class="p-3 border-t border-white/10 text-xs text-slate-400">
            <a href="${ctx}/fields" class="flex items-center gap-2 px-3 py-2 rounded-lg hover:bg-white/10 hover:text-white transition-colors">
                <i data-lucide="external-link" class="w-3.5 h-3.5"></i>
                <span>Xem trang đặt sân</span>
            </a>
        </div>
    </aside>

    <%-- Main Operations Area --%>
    <div class="flex-1 min-w-0 flex flex-col">
        <%-- Context Topbar --%>
        <div class="bg-[var(--ks-surface)] border-b border-[var(--ks-border)] px-4 lg:px-8 py-2.5 flex items-center justify-between gap-3">
            <div class="flex items-center gap-2.5">
                <button type="button" @click="sidebarOpen = true"
                        class="lg:hidden ks-btn ks-btn-outline ks-btn-sm">
                    <i data-lucide="panel-left" class="w-4 h-4"></i>
                    <span>${section == 'admin' ? 'Menu Quản trị' : 'Menu Chủ sân'}</span>
                </button>
                <div class="hidden sm:flex items-center gap-2 text-xs font-semibold text-[var(--ks-text-muted)]">
                    <span class="w-2 h-2 rounded-full bg-[#16A34A]"></span>
                    <span>${section == 'admin' ? 'Bảng điều khiển Quản trị' : 'Bảng điều hành Chủ sân'}</span>
                    <span>/</span>
                    <span class="text-[var(--ks-text)]"><c:out value="${title}"/></span>
                </div>
            </div>
            <div class="flex items-center gap-2 text-xs text-[var(--ks-text-muted)] ks-num">
                <span class="hidden md:inline">Giờ vàng: <strong class="text-[#F97316]">17:00–21:00</strong></span>
            </div>
        </div>

        <main class="flex-1 w-full max-w-6xl mx-auto px-4 lg:px-8 py-6">
            <jsp:doBody/>
        </main>
    </div>
</div>

<t:footer/>
