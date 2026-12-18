// Lưới ô giờ chọn sân (slot picker) của Kèo Sân — Timeline / Pitch Grid.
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

    function canEndAt(startMin, endMin, dateStr) {
        if (endMin < startMin + 60 || endMin > startMin + 240 || endMin > 23 * 60) return false;
        for (var m = startMin; m < endMin; m += 30) {
            if (isBooked(m) || isPast(m, dateStr)) return false;
        }
        return true;
    }

    function render() {
        var dateStr = dateInput.value;
        var pickingEnd = selStart !== null && selEnd === null;
        grid.innerHTML = '';
        for (var min = 5 * 60; min <= 23 * 60; min += 30) {
            var cell = document.createElement('button');
            cell.type = 'button';
            cell.className = 'slot-cell';
            cell.textContent = toHHMM(min);
            var hour = Math.floor(min / 60);
            var isPeak = hour >= 17 && hour < 21;

            if (pickingEnd && min > selStart) {
                if (canEndAt(selStart, min, dateStr)) {
                    if (isPeak) cell.classList.add('slot-peak');
                    cell.title = 'Chọn giờ kết thúc: ' + toHHMM(selStart) + ' – ' + toHHMM(min);
                    (function (m) {
                        cell.addEventListener('click', function () { pick(m); });
                    })(min);
                } else if (isBooked(min)) {
                    cell.classList.add('slot-booked');
                    cell.disabled = true;
                    cell.title = 'Khung giờ đã có người đặt hoặc đang bảo trì';
                } else if (isPast(min, dateStr)) {
                    cell.classList.add('slot-past');
                    cell.disabled = true;
                    cell.title = 'Đã qua giờ';
                } else {
                    cell.classList.add('slot-past');
                    cell.disabled = true;
                    if (min < selStart + 60) {
                        cell.title = 'Tối thiểu 60 phút (chọn từ ' + toHHMM(selStart + 60) + ')';
                    } else if (min > selStart + 240) {
                        cell.title = 'Tối đa 240 phút (4 tiếng)';
                    } else {
                        cell.title = 'Khoảng giờ có khung đã đặt hoặc đã qua';
                    }
                }
            } else if (pickingEnd && min === selStart) {
                if (isPeak) cell.classList.add('slot-peak');
                cell.title = 'Bấm lại để bỏ chọn giờ bắt đầu';
                (function (m) {
                    cell.addEventListener('click', function () { pick(m); });
                })(min);
            } else {
                if (min >= 22 * 60 + 30) {
                    cell.classList.add('slot-past');
                    cell.disabled = true;
                    cell.title = min === 23 * 60 ? 'Giờ đóng cửa 23:00' : 'Không đủ 60 phút trước giờ đóng cửa 23:00';
                } else if (isBooked(min)) {
                    cell.classList.add('slot-booked');
                    cell.disabled = true;
                    cell.title = 'Khung giờ đã có người đặt hoặc đang bảo trì';
                } else if (isPast(min, dateStr)) {
                    cell.classList.add('slot-past');
                    cell.disabled = true;
                    cell.title = 'Đã qua giờ';
                } else {
                    if (isPeak) cell.classList.add('slot-peak');
                    cell.title = isPeak ? 'Giờ vàng 17:00–21:00' : 'Giờ thường';
                    (function (m) {
                        cell.addEventListener('click', function () { pick(m); });
                    })(min);
                }
            }

            if (selStart !== null && min === selStart) cell.classList.add('slot-selected');
            if (selStart !== null && selEnd !== null && min > selStart && min < selEnd) {
                cell.classList.add('slot-in-range');
            }
            if (selEnd !== null && min === selEnd) cell.classList.add('slot-selected');
            grid.appendChild(cell);
        }
        updateSummary();
    }

    function pick(min) {
        var dateStr = dateInput.value;
        if (selStart === null || (selStart !== null && selEnd !== null)) {
            if (min >= 22 * 60 + 30 || isBooked(min) || isPast(min, dateStr)) return;
            selStart = min;
            selEnd = null;
        } else if (min === selStart) {
            selStart = null;
            selEnd = null;
        } else if (min > selStart) {
            if (!canEndAt(selStart, min, dateStr)) return;
            selEnd = min;
        } else {
            if (min >= 22 * 60 + 30 || isBooked(min) || isPast(min, dateStr)) return;
            selStart = min;
            selEnd = null;
        }
        startInput.value = selStart !== null ? toHHMM(selStart) : '';
        endInput.value = selEnd !== null ? toHHMM(selEnd) : '';
        render();
    }

    function updateSummary() {
        var breakdown = { normalMinutes: 0, peakMinutes: 0, normalTotal: 0, peakTotal: 0, total: 0 };
        var hasRange = selStart !== null && selEnd !== null;
        if (hasRange) {
            breakdown = calcPriceBreakdown(toHHMM(selStart), toHHMM(selEnd), priceNormal, pricePeak);
        }
        if (onSelect) {
            onSelect(
                hasRange ? toHHMM(selStart) : '',
                hasRange ? toHHMM(selEnd) : '',
                breakdown.total,
                breakdown
            );
        }
        if (!summaryEl) return;
        if (hasRange) {
            summaryEl.innerHTML = '<span class="inline-flex items-center gap-1.5 text-emerald-600 dark:text-emerald-400 font-semibold">'
                + 'Đã chọn <b class="ks-num">' + toHHMM(selStart) + ' – ' + toHHMM(selEnd)
                + '</b> · Tiền sân: <b class="ks-num">' + formatVND(breakdown.total) + '</b></span>';
        } else if (selStart !== null) {
            summaryEl.innerHTML = '<span class="text-orange-600 dark:text-orange-400 font-medium">Giờ bắt đầu: <b class="ks-num">'
                + toHHMM(selStart) + '</b> — bấm ô tiếp theo để chọn giờ kết thúc (tối thiểu 60 phút).</span>';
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
                if (startInput.value && endInput.value) {
                    selStart = toMin(startInput.value);
                    selEnd = toMin(endInput.value);
                }
                render();
            })
            .catch(function () { booked = []; render(); });
    }

    dateInput.addEventListener('change', loadAvailability);
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', loadAvailability);
    } else {
        loadAvailability();
    }
}
