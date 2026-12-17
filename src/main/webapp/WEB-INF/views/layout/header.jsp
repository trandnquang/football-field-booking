<%--
  Header dùng chung của Kèo Sân — Stadium Matchday & Tactical Operations.
  Thư viện: Tailwind CSS v4 (static build) + Flowbite 5.0.0 + Alpine.js 3.17.6 + Lucide 1.94.0.
  Typography: Barlow Condensed (700/800) + Be Vietnam Pro (400/500/600/700).
--%>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<!DOCTYPE html>
<html lang="vi" data-theme="keosan-light">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><c:out value="${title}"/> | Kèo Sân</title>
    <meta name="description" content="Kèo Sân — nền tảng đặt và quản lý sân bóng đá 5/7/11 người. Lịch trống theo thời gian thực, giá giờ vàng minh bạch, đặt sân trong 2 phút.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@700;800&family=Be+Vietnam+Pro:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/flowbite@5.0.0/dist/flowbite.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/tailwind.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/keosan-theme.css">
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

<main class="${title == 'Trang chủ' ? 'flex-1 w-full' : 'flex-1 mx-auto w-full max-w-7xl px-4 lg:px-8 py-6 sm:py-8'}">
