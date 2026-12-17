<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="dashboard">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="flex flex-wrap items-end justify-between gap-3 mb-6">
    <div>
        <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Field Operations Console</div>
        <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Kênh chủ sân</h1>
        <p class="text-sm text-[var(--ks-text-muted)]">Xin chào <c:out value="${sessionScope.currentUser.fullName}"/> — theo dõi doanh thu, lấp đầy giờ vàng và sân bóng của bạn.</p>
    </div>
    <a href="${ctx}/owner/fields/form" class="ks-btn ks-btn-peak">
        <i data-lucide="plus-circle" class="w-4 h-4"></i> Đăng sân mới
    </a>
</div>

<%-- KPI SCOREBOARD CARDS --%>
<div class="grid gap-4 sm:grid-cols-3 mb-6 ks-num">
    <div class="ks-card p-5 border-l-4 border-l-[#16A34A] flex items-center justify-between gap-3">
        <div>
            <div class="text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)]">Tổng lượt đặt</div>
            <div class="font-display text-4xl font-extrabold mt-1">${bookingCount}</div>
            <div class="text-xs text-[var(--ks-text-muted)] mt-0.5">${fieldCount} sân đang quản lý</div>
        </div>
        <span class="w-12 h-12 rounded-xl bg-emerald-500/15 text-[#16A34A] flex items-center justify-center shrink-0">
            <i data-lucide="calendar-check" class="w-6 h-6"></i>
        </span>
    </div>

    <div class="ks-card p-5 border-l-4 border-l-[#0284C7] flex items-center justify-between gap-3">
        <div>
            <div class="text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)]">Doanh thu thực nhận</div>
            <div class="font-display text-3xl sm:text-4xl font-extrabold text-[#16A34A] mt-1">
                <fmt:formatNumber value="${revenue}" type="number"/>đ
            </div>
            <div class="text-xs text-[var(--ks-text-muted)] mt-0.5">Đơn đã xác nhận / hoàn thành</div>
        </div>
        <span class="w-12 h-12 rounded-xl bg-sky-500/15 text-[#0284C7] flex items-center justify-center shrink-0">
            <i data-lucide="wallet" class="w-6 h-6"></i>
        </span>
    </div>

    <div class="ks-card p-5 border-l-4 border-l-[#F97316] flex items-center justify-between gap-3">
        <div>
            <div class="text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)]">Lấp đầy giờ vàng</div>
            <div class="font-display text-4xl font-extrabold text-[#F97316] mt-1">${peakFillRate}%</div>
            <div class="text-xs text-[var(--ks-text-muted)] mt-0.5">Khung 17:00–21:00 (7 ngày qua)</div>
        </div>
        <span class="w-12 h-12 rounded-xl bg-orange-500/15 text-[#F97316] flex items-center justify-center shrink-0">
            <i data-lucide="flame" class="w-6 h-6"></i>
        </span>
    </div>
</div>

<%-- BIỂU ĐỒ DỮ LIỆU THẬT TỪ BACKEND (Chart.js) --%>
<c:if test="${not empty lstField}">
    <div class="grid gap-5 lg:grid-cols-[1.5fr_1fr] mb-8">
        <div class="ks-card p-5">
            <div class="flex items-center justify-between gap-2 mb-4">
                <h2 class="font-display text-xl font-extrabold uppercase tracking-wide">Bảng giá các sân (Giờ thường vs Giờ vàng)</h2>
                <span class="text-xs text-[var(--ks-text-muted)]">VNĐ / giờ</span>
            </div>
            <div class="h-60">
                <canvas id="ownerPriceChart"></canvas>
            </div>
        </div>

        <div class="ks-card p-5 flex flex-col justify-between">
            <div class="flex items-center justify-between gap-2 mb-3">
                <h2 class="font-display text-xl font-extrabold uppercase tracking-wide">Tỷ lệ lấp đầy giờ vàng</h2>
                <span class="ks-pill ks-pill-peak ks-num">17h–21h</span>
            </div>
            <div class="h-48 flex items-center justify-center">
                <canvas id="ownerPeakChart"></canvas>
            </div>
            <p class="text-xs text-center text-[var(--ks-text-muted)] mt-2 ks-num">
                Dựa trên tổng phút khung 17:00–21:00 trong 7 ngày gần nhất.
            </p>
        </div>
    </div>

    <script>
        (function () {
            var labels = [
                <c:forEach var="f" items="${lstField}" varStatus="st">
                    "${fn:escapeXml(f.name)}"${!st.last ? ',' : ''}
                </c:forEach>
            ];
            var normalPrices = [
                <c:forEach var="f" items="${lstField}" varStatus="st">
                    ${f.priceNormal}${!st.last ? ',' : ''}
                </c:forEach>
            ];
            var peakPrices = [
                <c:forEach var="f" items="${lstField}" varStatus="st">
                    ${f.pricePeak}${!st.last ? ',' : ''}
                </c:forEach>
            ];
            var fillRate = ${peakFillRate};

            function drawCharts() {
                if (!window.Chart) return;
                var dark = document.documentElement.getAttribute('data-theme') === 'keosan-dark';
                var textColor = dark ? '#CBD5E1' : '#334155';
                var gridColor = dark ? 'rgba(148,163,184,0.12)' : 'rgba(15,23,42,0.08)';

                var ctx1 = document.getElementById('ownerPriceChart');
                if (ctx1) {
                    if (ctx1._chart) ctx1._chart.destroy();
                    ctx1._chart = new Chart(ctx1, {
                        type: 'bar',
                        data: {
                            labels: labels,
                            datasets: [
                                { label: 'Giờ thường', data: normalPrices, backgroundColor: '#16A34A', borderRadius: 6 },
                                { label: 'Giờ vàng 17h–21h', data: peakPrices, backgroundColor: '#F97316', borderRadius: 6 }
                            ]
                        },
                        options: {
                            responsive: true,
                            maintainAspectRatio: false,
                            plugins: { legend: { labels: { color: textColor } } },
                            scales: {
                                x: { ticks: { color: textColor }, grid: { display: false } },
                                y: { ticks: { color: textColor }, grid: { color: gridColor } }
                            }
                        }
                    });
                }

                var ctx2 = document.getElementById('ownerPeakChart');
                if (ctx2) {
                    if (ctx2._chart) ctx2._chart.destroy();
                    ctx2._chart = new Chart(ctx2, {
                        type: 'doughnut',
                        data: {
                            labels: ['Đã đặt', 'Còn trống'],
                            datasets: [{
                                data: [fillRate, Math.max(0, 100 - fillRate)],
                                backgroundColor: ['#F97316', dark ? '#1E293B' : '#E2E8F0'],
                                borderWidth: 0
                            }]
                        },
                        options: {
                            responsive: true,
                            maintainAspectRatio: false,
                            cutout: '70%',
                            plugins: { legend: { position: 'bottom', labels: { color: textColor } } }
                        }
                    });
                }
            }

            document.addEventListener('DOMContentLoaded', drawCharts);
            window.addEventListener('keosan-theme-change', drawCharts);
        })();
    </script>
</c:if>

<h2 class="font-display text-2xl font-extrabold uppercase tracking-tight mb-4">Sân của bạn</h2>
<c:if test="${empty lstField}">
    <div class="ks-card p-8 text-center text-[var(--ks-text-muted)]">
        Bạn chưa có sân nào. Bấm "Đăng sân mới" để bắt đầu cho thuê sân.
    </div>
</c:if>

<div class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
    <c:forEach var="f" items="${lstField}">
        <c:set var="fallbackIdx" value="${(f.id % 6) + 1}"/>
        <c:set var="fallbackImg" value="${ctx}/assets/img/fields/pitch-${fallbackIdx}.jpg"/>
        <article class="ks-card ks-card-hover overflow-hidden flex flex-col">
            <div class="relative bg-[#0B1220]">
                <img src="${empty f.imageUrl ? fallbackImg : f.imageUrl}"
                     data-fallback="${fallbackImg}"
                     onerror="imgFallback(this)" class="field-img" alt="<c:out value='${f.name}'/>" loading="lazy">
                <span class="absolute top-3 left-3 ks-badge-metal ks-badge-metal-${f.size}">SÂN ${f.size}</span>
                <div class="absolute top-3 right-3">
                    <c:choose>
                        <c:when test="${f.approvalStatus == 'APPROVED'}"><span class="ks-pill ks-pill-success">Đã duyệt</span></c:when>
                        <c:when test="${f.approvalStatus == 'PENDING'}"><span class="ks-pill ks-pill-warning">Chờ duyệt</span></c:when>
                        <c:otherwise><span class="ks-pill ks-pill-danger">Bị từ chối</span></c:otherwise>
                    </c:choose>
                </div>
            </div>
            <div class="p-4 flex flex-col flex-1 gap-3">
                <div>
                    <h3 class="font-bold text-base line-clamp-1"><c:out value="${f.name}"/></h3>
                    <div class="text-xs text-[var(--ks-text-muted)] mt-0.5 ks-num">
                        <fmt:formatNumber value="${f.priceNormal}" type="number"/>đ · Vàng <fmt:formatNumber value="${f.pricePeak}" type="number"/>đ
                        <c:if test="${f.reviewCount > 0}"> · ★ <fmt:formatNumber value="${f.avgRating}" maxFractionDigits="1"/> (${f.reviewCount})</c:if>
                    </div>
                </div>
                <div class="mt-auto flex gap-2 pt-2 border-t border-[var(--ks-border)]">
                    <a href="${ctx}/owner/fields/form?id=${f.id}" class="ks-btn ks-btn-outline ks-btn-sm flex-1 justify-center">Sửa sân</a>
                    <a href="${ctx}/owner/services?fieldId=${f.id}" class="ks-btn ks-btn-outline ks-btn-sm flex-1 justify-center">Dịch vụ</a>
                </div>
            </div>
        </article>
    </c:forEach>
</div>

</t:dashboard-layout>
