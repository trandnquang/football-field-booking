<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi" class="">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${title}" default="SanBong"/> | Dat San Bong Da</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = { darkMode: 'class' };
        // Bat dark mode som de tranh nhap nhay
        if (localStorage.getItem('theme') === 'dark') {
            document.documentElement.classList.add('dark');
        }
    </script>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
</head>
<body class="bg-white text-zinc-900 dark:bg-zinc-950 dark:text-zinc-100 min-h-screen flex flex-col">
<header class="border-b border-zinc-200 dark:border-zinc-800 sticky top-0 bg-white/90 dark:bg-zinc-950/90 backdrop-blur z-10">
    <div class="max-w-6xl mx-auto px-4 py-3 flex items-center gap-4 flex-wrap">
        <a href="${pageContext.request.contextPath}/home" class="font-bold text-lg text-emerald-600">SanBong<span class="text-zinc-900 dark:text-white">.vn</span></a>
        <nav class="flex items-center gap-4 text-sm flex-wrap">
            <a class="hover:text-emerald-600" href="${pageContext.request.contextPath}/fields">Tim san</a>
            <c:if test="${not empty sessionScope.currentUser}">
                <a class="hover:text-emerald-600" href="${pageContext.request.contextPath}/my-bookings">Lich cua toi</a>
                <a class="hover:text-emerald-600" href="${pageContext.request.contextPath}/owner/fields/form">Dang san cho thue</a>
                <c:if test="${sessionScope.currentUser.role == 'OWNER' or sessionScope.currentUser.role == 'ADMIN'}">
                    <a class="hover:text-emerald-600" href="${pageContext.request.contextPath}/owner/dashboard">Kenh chu san</a>
                </c:if>
                <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                    <a class="hover:text-emerald-600" href="${pageContext.request.contextPath}/admin/dashboard">Quan tri</a>
                </c:if>
            </c:if>
        </nav>
        <div class="ml-auto flex items-center gap-3 text-sm">
            <button id="themeToggle" type="button" class="border border-zinc-300 dark:border-zinc-700 rounded-full px-3 py-1">Dark</button>
            <c:choose>
                <c:when test="${empty sessionScope.currentUser}">
                    <a href="${pageContext.request.contextPath}/login" class="hover:text-emerald-600">Dang nhap</a>
                    <a href="${pageContext.request.contextPath}/register" class="bg-emerald-600 text-white rounded-full px-4 py-1.5">Dang ky</a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/profile" class="hover:text-emerald-600"><c:out value="${sessionScope.currentUser.fullName}"/></a>
                    <a href="${pageContext.request.contextPath}/logout" class="hover:text-emerald-600">Dang xuat</a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</header>
<main class="max-w-6xl mx-auto px-4 py-6 w-full flex-1">
    <c:if test="${not empty sessionScope.flashMessage}">
        <div class="mb-4 rounded-xl bg-emerald-50 dark:bg-emerald-950 border border-emerald-200 dark:border-emerald-800 px-4 py-3 text-emerald-800 dark:text-emerald-200">
            <c:out value="${sessionScope.flashMessage}"/>
        </div>
        <c:remove var="flashMessage" scope="session"/>
    </c:if>
    <c:if test="${not empty sessionScope.flashError}">
        <div class="mb-4 rounded-xl bg-red-50 dark:bg-red-950 border border-red-200 dark:border-red-800 px-4 py-3 text-red-800 dark:text-red-200">
            <c:out value="${sessionScope.flashError}"/>
        </div>
        <c:remove var="flashError" scope="session"/>
    </c:if>
    <c:if test="${not empty error}">
        <div class="mb-4 rounded-xl bg-red-50 dark:bg-red-950 border border-red-200 dark:border-red-800 px-4 py-3 text-red-800 dark:text-red-200">
            <c:out value="${error}"/>
        </div>
    </c:if>
    <c:if test="${not empty message}">
        <div class="mb-4 rounded-xl bg-emerald-50 dark:bg-emerald-950 border border-emerald-200 dark:border-emerald-800 px-4 py-3 text-emerald-800 dark:text-emerald-200">
            <c:out value="${message}"/>
        </div>
    </c:if>
