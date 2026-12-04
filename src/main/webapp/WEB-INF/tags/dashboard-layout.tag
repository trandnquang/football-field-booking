<%@ tag pageEncoding="UTF-8" body-content="scriptless" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<%@ attribute name="section" required="true" type="java.lang.String" %>
<%@ attribute name="active" required="false" type="java.lang.String" %>
<%--
  Custom Tag: Layout Sidebar thống nhất (DaisyUI Drawer) cho Kênh Chủ sân (/owner/*)
  và Trang Quản trị (/admin/*). Responsive tốt trên cả desktop và điện thoại.
--%>
<!DOCTYPE html>
<html lang="vi" data-theme="keosan-light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${title}"/> | Kèo Sân</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/daisyui@4.12.24/dist/full.min.css" rel="stylesheet" type="text/css">
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = {
            theme: { extend: { fontFamily: { sans: ['Inter', 'ui-sans-serif', 'system-ui', 'sans-serif'] } } }
        }
    </script>
    <style>
        [data-theme="keosan-light"] {
            color-scheme: light;
            --p: 59.6% 0.145 163.225; --pc: 100% 0 0;
            --s: 51.09% 0.0861 186.39; --sc: 100% 0 0;
            --a: 66.6% 0.179 58.318; --ac: 100% 0 0;
            --n: 21.03% 0.0059 285.89; --nc: 98.51% 0 0;
            --b1: 100% 0 0; --b2: 97.5% 0.0013 286.38; --b3: 91.97% 0.0040 286.32; --bc: 21.03% 0.0059 285.89;
            --in: 62.3% 0.214 259.815; --inc: 100% 0 0;
            --su: 59.6% 0.145 163.225; --suc: 100% 0 0;
            --wa: 66.6% 0.179 58.318; --wac: 100% 0 0;
            --er: 57.7% 0.245 27.325; --erc: 100% 0 0;
            --rounded-box: 0.5rem; --rounded-btn: 0.5rem; --rounded-badge: 0.5rem;
        }
        [data-theme="keosan-dark"] {
            color-scheme: dark;
            --p: 69.6% 0.17 162.48; --pc: 21.03% 0.0059 285.89;
            --s: 78.45% 0.1325 181.91; --sc: 21.03% 0.0059 285.89;
            --a: 76.9% 0.188 70.08; --ac: 21.03% 0.0059 285.89;
            --n: 98.51% 0 0; --nc: 21.03% 0.0059 285.89;
            --b1: 21.03% 0.0059 285.89; --b2: 26.5% 0.0055 286.03; --b3: 35.5% 0.0119 285.81; --bc: 98.51% 0 0;
            --in: 70.7% 0.165 254.624; --inc: 21.03% 0.0059 285.89;
            --su: 69.6% 0.17 162.48; --suc: 21.03% 0.0059 285.89;
            --wa: 76.9% 0.188 70.08; --wac: 21.03% 0.0059 285.89;
            --er: 70.4% 0.191 22.216; --erc: 21.03% 0.0059 285.89;
            --rounded-box: 0.5rem; --rounded-btn: 0.5rem; --rounded-badge: 0.5rem;
        }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
    <script>
        (function () {
            var saved = localStorage.getItem('keosan-theme');
            if (saved === 'keosan') { saved = 'keosan-light'; }
            if (saved === 'keosan-light' || saved === 'keosan-dark') {
                document.documentElement.setAttribute('data-theme', saved);
            }
        })();
    </script>
</head>
<body class="min-h-screen bg-base-200 text-base-content antialiased">

<t:navbar/>
<t:toast/>

<div class="drawer lg:drawer-open">
    <input id="dashboard-drawer" type="checkbox" class="drawer-toggle">

    <div class="drawer-content flex flex-col">
        <div class="flex items-center gap-2 px-4 pt-4 lg:hidden">
            <label for="dashboard-drawer" class="btn btn-outline btn-sm drawer-button">
                <i data-lucide="panel-left" class="w-4 h-4"></i>
                <span>${section == 'admin' ? 'Menu Quản trị' : 'Menu Chủ sân'}</span>
            </label>
        </div>

        <main class="flex-1 w-full max-w-6xl mx-auto px-4 lg:px-8 py-6">
            <jsp:doBody/>
        </main>
    </div>

    <div class="drawer-side z-30">
        <label for="dashboard-drawer" aria-label="Đóng menu" class="drawer-overlay"></label>
        <aside class="bg-base-100 border-r border-base-300 min-h-full w-64 p-4 pt-20 lg:pt-6">
            <div class="text-xs font-bold uppercase tracking-wider opacity-60 px-3 mb-2">
                ${section == 'admin' ? 'Quản trị Kèo Sân' : 'Kênh Chủ sân'}
            </div>
            <ul class="menu gap-1 p-0">
                <c:choose>
                    <c:when test="${section == 'owner'}">
                        <li>
                            <a href="${pageContext.request.contextPath}/owner/dashboard" class="${active == 'dashboard' ? 'active' : ''}">
                                <i data-lucide="layout-dashboard" class="w-4 h-4"></i> Tổng quan
                            </a>
                        </li>
                        <li>
                            <a href="${pageContext.request.contextPath}/owner/fields" class="${active == 'fields' ? 'active' : ''}">
                                <i data-lucide="volleyball" class="w-4 h-4"></i> Sân của tôi
                            </a>
                        </li>
                        <li>
                            <a href="${pageContext.request.contextPath}/owner/fields/form" class="${active == 'field-form' ? 'active' : ''}">
                                <i data-lucide="plus-circle" class="w-4 h-4"></i> Đăng sân mới
                            </a>
                        </li>
                        <li>
                            <a href="${pageContext.request.contextPath}/owner/bookings" class="${active == 'bookings' ? 'active' : ''}">
                                <i data-lucide="calendar-days" class="w-4 h-4"></i> Lịch đặt & Khóa sân
                            </a>
                        </li>
                        <li>
                            <a href="${pageContext.request.contextPath}/owner/reviews" class="${active == 'reviews' ? 'active' : ''}">
                                <i data-lucide="message-square-heart" class="w-4 h-4"></i> Đánh giá & Trả lời
                            </a>
                        </li>
                    </c:when>
                    <c:otherwise>
                        <li>
                            <a href="${pageContext.request.contextPath}/admin/dashboard" class="${active == 'dashboard' ? 'active' : ''}">
                                <i data-lucide="shield-check" class="w-4 h-4"></i> Tổng quan
                            </a>
                        </li>
                        <li>
                            <a href="${pageContext.request.contextPath}/admin/fields" class="${active == 'fields' ? 'active' : ''}">
                                <i data-lucide="badge-check" class="w-4 h-4"></i> Duyệt & Quản lý sân
                            </a>
                        </li>
                        <li>
                            <a href="${pageContext.request.contextPath}/admin/users" class="${active == 'users' ? 'active' : ''}">
                                <i data-lucide="users" class="w-4 h-4"></i> Người dùng
                            </a>
                        </li>
                        <li>
                            <a href="${pageContext.request.contextPath}/admin/bookings" class="${active == 'bookings' ? 'active' : ''}">
                                <i data-lucide="calendar-days" class="w-4 h-4"></i> Toàn bộ lịch đặt
                            </a>
                        </li>
                        <li>
                            <a href="${pageContext.request.contextPath}/admin/reviews" class="${active == 'reviews' ? 'active' : ''}">
                                <i data-lucide="message-square-heart" class="w-4 h-4"></i> Kiểm duyệt đánh giá
                            </a>
                        </li>
                        <li>
                            <a href="${pageContext.request.contextPath}/admin/chat-logs" class="${active == 'chat-logs' ? 'active' : ''}">
                                <i data-lucide="bot" class="w-4 h-4"></i> Nhật ký Chatbot & Email
                            </a>
                        </li>
                    </c:otherwise>
                </c:choose>
            </ul>
        </aside>
    </div>
</div>

<t:footer/>
