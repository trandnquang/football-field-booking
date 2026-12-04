<%--
  Header dùng chung của Kèo Sân.
  Giao diện: DaisyUI 4 + Tailwind Play CDN + Alpine.js + Lucide icons.
  Hai theme tùy biến: "keosan" (sáng) và "keosan-dark" (tối),
  màu chính xanh sân cỏ, điểm nhấn cam năng lượng.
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
    <meta name="description" content="Kèo Sân — nền tảng đặt sân bóng đá 5/7/11 người. Tìm sân trống, xem giá giờ vàng, đánh giá thật và đặt sân trong 2 phút.">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <%-- Giao diện: DaisyUI 4 (CSS dựng sẵn) + Tailwind Play CDN (sinh utility trong trình duyệt).
         Thứ tự đúng theo tài liệu DaisyUI v4: link CSS trước, script Tailwind sau.
         Theme tùy biến khai báo bằng biến màu OKLCH trong khối style bên dưới. --%>
    <link href="https://cdn.jsdelivr.net/npm/daisyui@4.12.24/dist/full.min.css" rel="stylesheet" type="text/css">
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        // Cấu hình Tailwind Play CDN: font chữ mặc định của toàn site
        tailwind.config = {
            theme: {
                extend: {
                    fontFamily: { sans: ['Inter', 'ui-sans-serif', 'system-ui', 'sans-serif'] }
                }
            }
        }
    </script>
    <style>
        /* Theme "keosan-light" (Sport-Minimalist sáng):
           Xanh cỏ đậm Emerald #059669 (--p) + Cam hổ phách Amber #D97706 (--a), bo góc 0.5rem */
        [data-theme="keosan-light"] {
            color-scheme: light;
            --p: 59.6% 0.145 163.225;
            --pc: 100% 0 0;
            --s: 51.09% 0.0861 186.39;
            --sc: 100% 0 0;
            --a: 66.6% 0.179 58.318;
            --ac: 100% 0 0;
            --n: 21.03% 0.0059 285.89;
            --nc: 98.51% 0 0;
            --b1: 100% 0 0;
            --b2: 97.5% 0.0013 286.38;
            --b3: 91.97% 0.0040 286.32;
            --bc: 21.03% 0.0059 285.89;
            --in: 62.3% 0.214 259.815;
            --inc: 100% 0 0;
            --su: 59.6% 0.145 163.225;
            --suc: 100% 0 0;
            --wa: 66.6% 0.179 58.318;
            --wac: 100% 0 0;
            --er: 57.7% 0.245 27.325;
            --erc: 100% 0 0;
            --rounded-box: 0.5rem;
            --rounded-btn: 0.5rem;
            --rounded-badge: 0.5rem;
            --animation-btn: 0.2s;
            --animation-input: 0.2s;
            --btn-focus-scale: 0.97;
            --border-btn: 1px;
            --tab-border: 1px;
            --tab-radius: 0.5rem;
        }
        /* Theme "keosan-dark" (Sport-Minimalist tối):
           Emerald sáng tương phản cao + Amber sáng trên nền #18181b */
        [data-theme="keosan-dark"] {
            color-scheme: dark;
            --p: 69.6% 0.17 162.48;
            --pc: 21.03% 0.0059 285.89;
            --s: 78.45% 0.1325 181.91;
            --sc: 21.03% 0.0059 285.89;
            --a: 76.9% 0.188 70.08;
            --ac: 21.03% 0.0059 285.89;
            --n: 98.51% 0 0;
            --nc: 21.03% 0.0059 285.89;
            --b1: 21.03% 0.0059 285.89;
            --b2: 26.5% 0.0055 286.03;
            --b3: 35.5% 0.0119 285.81;
            --bc: 98.51% 0 0;
            --in: 70.7% 0.165 254.624;
            --inc: 21.03% 0.0059 285.89;
            --su: 69.6% 0.17 162.48;
            --suc: 21.03% 0.0059 285.89;
            --wa: 76.9% 0.188 70.08;
            --wac: 21.03% 0.0059 285.89;
            --er: 70.4% 0.191 22.216;
            --erc: 21.03% 0.0059 285.89;
            --rounded-box: 0.5rem;
            --rounded-btn: 0.5rem;
            --rounded-badge: 0.5rem;
            --animation-btn: 0.2s;
            --animation-input: 0.2s;
            --btn-focus-scale: 0.97;
            --border-btn: 1px;
            --tab-border: 1px;
            --tab-radius: 0.5rem;
        }
    </style>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/app.css">
    <script>
        // Áp dụng theme đã lưu trước khi vẽ trang để tránh nhấp nháy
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

<main class="mx-auto w-full max-w-7xl px-4 lg:px-8 py-6">
