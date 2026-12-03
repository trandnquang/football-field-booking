<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-2xl mx-auto border border-zinc-200 dark:border-zinc-800 rounded-2xl p-6">
    <h1 class="text-xl font-bold">Dat san: <c:out value="${field.name}"/></h1>
    <p class="text-sm text-zinc-500 mt-1">San ${field.size} nguoi · Thuong <fmt:formatNumber value="${field.priceNormal}"/>d/gio · Cao diem 17:00-21:00 <fmt:formatNumber value="${field.pricePeak}"/>d/gio</p>

    <form action="${pageContext.request.contextPath}/booking/create" method="post" class="space-y-4 mt-5">
        <input type="hidden" name="fieldId" value="${field.id}">
        <div>
            <label>Ngay da</label>
            <input type="date" name="bookingDate" id="bookingDate" min="${today}" value="${today}" required>
        </div>
        <div id="bookedInfo" class="text-sm text-zinc-500"></div>
        <div class="grid grid-cols-2 gap-4">
            <div>
                <label>Gio bat dau</label>
                <select name="startTime" id="startTime" required></select>
            </div>
            <div>
                <label>Gio ket thuc</label>
                <select name="endTime" id="endTime" required></select>
            </div>
        </div>
        <div>
            <label>Ghi chu (ten doi, so nguoi...)</label>
            <input type="text" name="note" placeholder="Vi du: FC Anh Em, 10 nguoi">
        </div>
        <p class="text-lg">Tong tien du kien: <strong id="totalPrice" class="text-emerald-600">0d</strong></p>
        <p class="text-xs text-zinc-500">Quy tac: buoc 30 phut, toi thieu 60 phut, toi da 240 phut, tu 05:00 den 23:00. Huy mien phi truoc gio da tren 2 tieng.</p>
        <button class="w-full bg-emerald-600 text-white rounded-xl py-2.5">Xac nhan dat san</button>
    </form>
</div>

<script>
    var priceNormal = ${field.priceNormal};
    var pricePeak = ${field.pricePeak};
    var fieldId = ${field.id};
    var ctx = '${pageContext.request.contextPath}';

    // Tao danh sach gio theo buoc 30 phut tu 05:00 den 23:00
    function fillTimes() {
        var startSel = document.getElementById('startTime');
        var endSel = document.getElementById('endTime');
        for (var m = 5 * 60; m <= 23 * 60; m += 30) {
            var h = Math.floor(m / 60), mm = m % 60;
            var v = (h < 10 ? '0' + h : h) + ':' + (mm === 0 ? '00' : '30');
            startSel.add(new Option(v, v));
            endSel.add(new Option(v, v));
        }
        startSel.value = '18:00';
        endSel.value = '19:30';
    }

    function updatePrice() {
        var s = document.getElementById('startTime').value;
        var e = document.getElementById('endTime').value;
        var total = calcPrice(s, e, priceNormal, pricePeak);
        document.getElementById('totalPrice').textContent = formatVND(total);
    }

    // Hoi API lich trong khi doi ngay
    function loadBooked() {
        var date = document.getElementById('bookingDate').value;
        fetch(ctx + '/api/availability?fieldId=' + fieldId + '&date=' + date)
            .then(function (r) { return r.json(); })
            .then(function (slots) {
                var info = document.getElementById('bookedInfo');
                if (slots.length === 0) {
                    info.textContent = 'Ngay nay san con trong toan bo.';
                } else {
                    var parts = slots.map(function (s) { return s.start + '-' + s.end; });
                    info.textContent = 'Da co nguoi dat: ' + parts.join(', ') + '. Hay chon khung khac.';
                }
            });
    }

    fillTimes();
    updatePrice();
    loadBooked();
    document.getElementById('startTime').addEventListener('change', updatePrice);
    document.getElementById('endTime').addEventListener('change', updatePrice);
    document.getElementById('bookingDate').addEventListener('change', loadBooked);
</script>

<jsp:include page="../layout/footer.jsp"/>
