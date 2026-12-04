// Kèo Sân — JavaScript dùng chung: đổi theme, định dạng tiền, tính giá.
// Giao diện chính dùng DaisyUI + Alpine.js; file này chỉ giữ tiện ích nhỏ.

// Đổi theme sáng/tối (DaisyUI data-theme: keosan-light / keosan-dark), lưu lựa chọn vào localStorage
document.addEventListener('DOMContentLoaded', function () {
    var btn = document.getElementById('themeToggle');
    if (btn) {
        btn.addEventListener('click', function () {
            var html = document.documentElement;
            var next = html.getAttribute('data-theme') === 'keosan-dark' ? 'keosan-light' : 'keosan-dark';
            html.setAttribute('data-theme', next);
            localStorage.setItem('keosan-theme', next);
        });
    }
});

// Định dạng tiền VNĐ: 650000 -> 650.000đ
function formatVND(n) {
    return Number(n).toString().replace(/\B(?=(\d{3})+(?!\d))/g, '.') + 'đ';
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

// Ảnh sân bị lỗi (link chết) -> thay bằng ảnh dự phòng trong assets
function imgFallback(img) {
    img.onerror = null;
    img.src = img.getAttribute('data-fallback');
}
