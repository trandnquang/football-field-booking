// Kèo Sân — JavaScript dùng chung: đổi theme sáng/tối, định dạng tiền, tính giá, ảnh dự phòng đa dạng.

(function () {
    function syncThemeClass(theme) {
        var html = document.documentElement;
        html.setAttribute('data-theme', theme);
        if (theme === 'keosan-dark') {
            html.classList.add('dark');
        } else {
            html.classList.remove('dark');
        }
        var btn = document.getElementById('themeToggle');
        if (btn) {
            var sun = btn.querySelector('[data-theme-icon="sun"]');
            var moon = btn.querySelector('[data-theme-icon="moon"]');
            if (sun && moon) {
                sun.classList.toggle('hidden', theme !== 'keosan-dark');
                moon.classList.toggle('hidden', theme === 'keosan-dark');
            }
        }
    }

    document.addEventListener('DOMContentLoaded', function () {
        var current = document.documentElement.getAttribute('data-theme') || 'keosan-light';
        syncThemeClass(current);

        var btn = document.getElementById('themeToggle');
        if (btn) {
            btn.addEventListener('click', function () {
                var html = document.documentElement;
                var next = html.getAttribute('data-theme') === 'keosan-dark' ? 'keosan-light' : 'keosan-dark';
                syncThemeClass(next);
                localStorage.setItem('keosan-theme', next);
                window.dispatchEvent(new CustomEvent('keosan-theme-change', { detail: next }));
            });
        }
    });
})();

// Định dạng tiền VNĐ: 650000 -> 650.000đ
function formatVND(n) {
    return Number(n || 0).toString().replace(/\B(?=(\d{3})+(?!\d))/g, '.') + 'đ';
}

// Tính tiền theo block 30 phút, giờ cao điểm 17:00-21:00 (giống PriceUtil ở Java)
function calcPrice(startVal, endVal, priceNormal, pricePeak) {
    function toMin(v) {
        var p = v.split(':');
        return parseInt(p[0], 10) * 60 + parseInt(p[1], 10);
    }
    var s = toMin(startVal), e = toMin(endVal), total = 0;
    for (var m = s; m < e; m += 30) {
        var hour = Math.floor(m / 60);
        var peak = hour >= 17 && hour < 21;
        total += (peak ? pricePeak : priceNormal) / 2;
    }
    return total;
}

// Tính tách bạch block thường và block giờ vàng để hiển thị minh bạch trên tóm tắt đơn
function calcPriceBreakdown(startVal, endVal, priceNormal, pricePeak) {
    function toMin(v) {
        var p = v.split(':');
        return parseInt(p[0], 10) * 60 + parseInt(p[1], 10);
    }
    var s = toMin(startVal), e = toMin(endVal);
    var normalBlocks = 0, peakBlocks = 0;
    for (var m = s; m < e; m += 30) {
        var hour = Math.floor(m / 60);
        if (hour >= 17 && hour < 21) peakBlocks++;
        else normalBlocks++;
    }
    var normalTotal = normalBlocks * (priceNormal / 2);
    var peakTotal = peakBlocks * (pricePeak / 2);
    return {
        normalMinutes: normalBlocks * 30,
        peakMinutes: peakBlocks * 30,
        normalTotal: normalTotal,
        peakTotal: peakTotal,
        total: normalTotal + peakTotal
    };
}

// Ảnh sân dự phòng đa dạng theo id (6 ảnh pitch-1..6.jpg)
function getFieldFallbackUrl(ctx, fieldId) {
    var idx = (Math.abs(parseInt(fieldId, 10) || 1) % 6) + 1;
    return (ctx || '') + '/assets/img/fields/pitch-' + idx + '.jpg';
}

// Ảnh sân bị lỗi (link chết) -> thay bằng ảnh dự phòng trong assets/img/fields/
function imgFallback(img) {
    img.onerror = null;
    var fb = img.getAttribute('data-fallback');
    if (fb) {
        img.src = fb;
    }
}
