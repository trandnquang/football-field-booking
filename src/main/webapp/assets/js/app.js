// Dark mode: luu lua chon vao localStorage
document.addEventListener('DOMContentLoaded', function () {
    var btn = document.getElementById('themeToggle');
    if (btn) {
        btn.addEventListener('click', function () {
            var isDark = document.documentElement.classList.toggle('dark');
            localStorage.setItem('theme', isDark ? 'dark' : 'light');
        });
    }
});

// Dinh dang tien VND: 650000 -> 650.000d
function formatVND(n) {
    return n.toString().replace(/\B(?=(\d{3})+(?!\d))/g, '.') + 'd';
}

// Tinh tien theo block 30 phut, gio cao diem 17:00-21:00 (giong PriceUtil o Java)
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
