// Lưới ô giờ chọn sân (slot picker) của Kèo Sân.
// Cách dùng: bấm ô đầu tiên = giờ bắt đầu, bấm ô tiếp theo = giờ kết thúc.
// Trạng thái ô: trống / giờ vàng (17:00-21:00) / đã đặt / đã qua (nếu là hôm nay).
// Dữ liệu giờ đã đặt lấy từ /api/availability?fieldId=..&date=..

function initSlotPicker(options) {
    var grid = document.getElementById(options.gridId);
    var dateInput = document.getElementById(options.dateId);
    var startInput = document.getElementById(options.startId);
    var endInput = document.getElementById(options.endId);
    var summaryEl = options.summaryId ? document.getElementById(options.summaryId) : null;
    var fieldId = options.fieldId;
    var priceNormal = options.priceNormal;
    var pricePeak = options.pricePeak;
    var contextPath = options.contextPath || '';
    var onSelect = typeof options.onSelect === 'function' ? options.onSelect : null;

    var booked = [];       // [{startMin, endMin}]
    var selStart = null;   // phút
    var selEnd = null;     // phút

    function toMin(hhmm) {
        var p = hhmm.split(':');
        return parseInt(p[0], 10) * 60 + parseInt(p[1], 10);
    }
    function toHHMM(min) {
        var h = Math.floor(min / 60), m = min % 60;
        return (h < 10 ? '0' : '') + h + ':' + (m < 10 ? '0' : '') + m;
    }
    function isBooked(min) {
        return booked.some(function (b) { return min >= b.startMin && min < b.endMin; });
    }
    function isPast(min, dateStr) {
        var today = new Date();
        var todayStr = today.getFullYear() + '-'
            + String(today.getMonth() + 1).padStart(2, '0') + '-'
            + String(today.getDate()).padStart(2, '0');
        if (dateStr !== todayStr) return false;
        return min <= today.getHours() * 60 + today.getMinutes();
    }

    function render() {
        var dateStr = dateInput.value;
        grid.innerHTML = '';
        for (var min = 5 * 60; min < 23 * 60; min += 30) {
            var cell = document.createElement('div');
            cell.className = 'slot-cell';
            cell.textContent = toHHMM(min);
            var hour = Math.floor(min / 60);
            if (hour >= 17 && hour < 21) cell.classList.add('slot-peak');
            if (isBooked(min)) {
                cell.classList.add('slot-booked');
            } else if (isPast(min, dateStr)) {
                cell.classList.add('slot-past');
            } else {
                (function (m) {
                    cell.addEventListener('click', function () { pick(m); });
                })(min);
            }
            if (selStart !== null && min === selStart) cell.classList.add('slot-selected');
            if (selStart !== null && selEnd !== null && min > selStart && min < selEnd) {
                cell.classList.add('slot-in-range');
            }
            if (selEnd !== null && min === selEnd - 30) cell.classList.add('slot-selected');
            grid.appendChild(cell);
        }
        updateSummary();
    }

    function pick(min) {
        if (selStart === null || (selStart !== null && selEnd !== null)) {
            // Bắt đầu chọn lại
            selStart = min;
            selEnd = null;
        } else if (min > selStart) {
            // Kiểm tra khoảng chọn có dính giờ đã đặt không
            for (var m = selStart; m <= min; m += 30) {
                if (isBooked(m)) {
                    alert('Khoảng giờ bạn chọn có khung đã có người đặt. Vui lòng chọn lại.');
                    selStart = null;
                    render();
                    return;
                }
            }
            selEnd = min + 30;
        } else {
            selStart = min;
            selEnd = null;
        }
        if (selStart !== null) startInput.value = toHHMM(selStart);
        if (selEnd !== null) endInput.value = toHHMM(selEnd);
        render();
    }

    function updateSummary() {
        var total = 0;
        var hasRange = selStart !== null && selEnd !== null;
        if (hasRange) {
            total = calcPrice(toHHMM(selStart), toHHMM(selEnd), priceNormal, pricePeak);
        }
        if (onSelect) {
            onSelect(hasRange ? toHHMM(selStart) : '', hasRange ? toHHMM(selEnd) : '', total);
        }
        if (!summaryEl) return;
        if (hasRange) {
            summaryEl.innerHTML = 'Đã chọn <b>' + toHHMM(selStart) + ' – ' + toHHMM(selEnd)
                + '</b> · Tiền sân: <b>' + formatVND(total) + '</b>';
        } else if (selStart !== null) {
            summaryEl.textContent = 'Giờ bắt đầu: ' + toHHMM(selStart) + ' — bấm ô tiếp theo để chọn giờ kết thúc.';
        } else {
            summaryEl.textContent = 'Bấm vào ô giờ để chọn giờ bắt đầu, bấm ô nữa để chọn giờ kết thúc.';
        }
    }

    function loadAvailability() {
        var dateStr = dateInput.value;
        if (!dateStr) return;
        fetch(contextPath + '/api/availability?fieldId=' + fieldId + '&date=' + dateStr)
            .then(function (r) { return r.json(); })
            .then(function (data) {
                booked = data.map(function (s) {
                    return { startMin: toMin(s.start), endMin: toMin(s.end) };
                });
                selStart = null;
                selEnd = null;
                // Khôi phục lựa chọn có sẵn (khi đến từ chatbot/trang chi tiết)
                if (startInput.value && endInput.value) {
                    selStart = toMin(startInput.value);
                    selEnd = toMin(endInput.value);
                }
                render();
            })
            .catch(function () { booked = []; render(); });
    }

    dateInput.addEventListener('change', loadAvailability);
    loadAvailability();
}
