<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<jsp:include page="layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<%-- FULL-BLEED STADIUM MATCHDAY HERO --%>
<section class="relative min-h-[520px] flex items-center overflow-hidden bg-[#0B1220] text-white">
    <img src="${ctx}/assets/img/hero-stadium.jpg"
         alt="Sân bóng đá đèn pha Kèo Sân"
         class="absolute inset-0 w-full h-full object-cover object-center opacity-55">
    <div class="absolute inset-0 bg-gradient-to-br from-[#0B1220]/95 via-[#0B1220]/80 to-[#064E3B]/75"></div>
    <div class="absolute inset-0 ks-tactical-grid pointer-events-none"></div>

    <div class="relative z-10 mx-auto w-full max-w-7xl px-4 lg:px-8 py-12 lg:py-16">
        <div class="max-w-4xl mx-auto text-center space-y-6">
            <div class="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-white/10 border border-emerald-400/35 backdrop-blur-sm text-xs font-bold uppercase tracking-widest text-emerald-300">
                <span class="w-2 h-2 rounded-full bg-[#22C55E] animate-pulse"></span>
                <span>Stadium Matchday &amp; Real-Time Pitch Booking</span>
            </div>

            <h1 class="font-display text-4xl sm:text-5xl lg:text-6xl font-extrabold uppercase tracking-tight leading-[1.05] text-white">
                Tìm sân trống, <span class="text-[#22C55E]">chốt kèo</span> trong 2 phút
            </h1>

            <p class="text-sm sm:text-base text-slate-300 max-w-2xl mx-auto leading-relaxed">
                Xem lịch trống từng ô 30 phút theo thời gian thực, giá giờ thường &amp; giờ vàng tách bạch, đánh giá từ đội đã đá thật. Không cần gọi điện, chống trùng lịch tuyệt đối.
            </p>

            <%-- MATCHDAY SEARCH CONSOLE --%>
            <form action="${ctx}/fields" method="get"
                  class="bg-[var(--ks-surface)] text-[var(--ks-text)] rounded-2xl p-3 sm:p-4 shadow-2xl border border-white/15 text-left space-y-3"
                  x-data='{
                      query: "",
                      selectedSize: "",
                      open: false,
                      items: ${empty searchSuggestionsJson ? "[]" : searchSuggestionsJson},
                      norm(s) {
                          return (s || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/đ/g, "d");
                      },
                      get matches() {
                          var q = this.norm(this.query.trim());
                          if (!q) return [];
                          var scored = [];
                          for (var i = 0; i < this.items.length; i++) {
                              var it = this.items[i];
                              if (this.selectedSize && String(it.size) !== String(this.selectedSize)) continue;
                              var nName = this.norm(it.name);
                              var nDist = this.norm(it.district);
                              var nCity = this.norm(it.city);
                              var score = 0;
                              if (nName.indexOf(q) === 0) score = 3;
                              else if (nName.indexOf(q) !== -1) score = 2;
                              else if (nDist.indexOf(q) !== -1 || nCity.indexOf(q) !== -1) score = 1;
                              if (score > 0) scored.push({ item: it, score: score });
                          }
                          scored.sort(function (a, b) { return b.score - a.score; });
                          return scored.slice(0, 5).map(function (s) { return s.item; });
                      }
                  }'
                  @click.outside="open = false">
                <input type="hidden" name="size" x-model="selectedSize">

                <%-- Quick Pitch Type Tabs --%>
                <div class="flex flex-wrap items-center justify-between gap-2 pb-2 border-b border-[var(--ks-border)]">
                    <div class="inline-flex flex-wrap gap-1.5" role="tablist" aria-label="Chọn nhanh loại sân">
                        <button type="button" @click="selectedSize = ''"
                                :class="selectedSize === '' ? 'bg-[#0B1220] text-white border-[#0B1220] dark:bg-[#16A34A] dark:border-[#16A34A]' : 'bg-[var(--ks-surface-alt)] text-[var(--ks-text-secondary)] border-[var(--ks-border)] hover:border-[#16A34A]'"
                                class="px-3 py-1.5 rounded-lg text-xs font-bold uppercase tracking-wide border transition-colors cursor-pointer">
                            Tất cả
                        </button>
                        <button type="button" @click="selectedSize = '5'"
                                :class="selectedSize === '5' ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-[var(--ks-surface-alt)] text-[var(--ks-text-secondary)] border-[var(--ks-border)] hover:border-[#16A34A]'"
                                class="px-3 py-1.5 rounded-lg text-xs font-bold uppercase tracking-wide border transition-colors cursor-pointer">
                            Sân 5
                        </button>
                        <button type="button" @click="selectedSize = '7'"
                                :class="selectedSize === '7' ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-[var(--ks-surface-alt)] text-[var(--ks-text-secondary)] border-[var(--ks-border)] hover:border-[#16A34A]'"
                                class="px-3 py-1.5 rounded-lg text-xs font-bold uppercase tracking-wide border transition-colors cursor-pointer">
                            Sân 7
                        </button>
                        <button type="button" @click="selectedSize = '11'"
                                :class="selectedSize === '11' ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-[var(--ks-surface-alt)] text-[var(--ks-text-secondary)] border-[var(--ks-border)] hover:border-[#16A34A]'"
                                class="px-3 py-1.5 rounded-lg text-xs font-bold uppercase tracking-wide border transition-colors cursor-pointer">
                            Sân 11
                        </button>
                    </div>
                    <span class="text-xs text-[var(--ks-text-muted)] hidden sm:inline-flex items-center gap-1.5 ks-num">
                        <i data-lucide="zap" class="w-3.5 h-3.5 text-[#F97316]"></i>
                        Giờ vàng 17:00–21:00
                    </span>
                </div>

                <%-- Search Inputs Row --%>
                <div class="grid gap-2.5 sm:grid-cols-[1fr_200px_auto]">
                    <div class="relative">
                        <div class="relative flex items-center">
                            <i data-lucide="search" class="w-4 h-4 text-[var(--ks-text-muted)] absolute left-3 pointer-events-none"></i>
                            <input type="text" name="keyword" x-model="query"
                                   @focus="open = true" @input="open = true"
                                   autocomplete="off"
                                   class="ks-input w-full pl-9 pr-3"
                                   placeholder="Nhập tên sân, quận, địa chỉ...">
                        </div>
                        <ul x-show="open && matches.length > 0" x-cloak
                            class="absolute left-0 right-0 mt-1.5 bg-[var(--ks-surface)] border border-[var(--ks-border)] rounded-xl shadow-2xl z-50 p-1.5 space-y-0.5">
                            <template x-for="m in matches" :key="m.id">
                                <li>
                                    <a :href="'${ctx}/fields/detail?id=' + m.id"
                                       class="flex items-center justify-between gap-2 px-3 py-2 rounded-lg hover:bg-[var(--ks-surface-alt)] transition-colors">
                                        <span class="min-w-0">
                                            <span class="block text-sm font-bold truncate" x-text="m.name"></span>
                                            <span class="block text-xs text-[var(--ks-text-muted)] truncate" x-text="(m.district ? m.district + ', ' : '') + m.city"></span>
                                        </span>
                                        <span class="ks-badge-metal shrink-0" x-text="'SÂN ' + m.size"></span>
                                    </a>
                                </li>
                            </template>
                        </ul>
                    </div>

                    <select name="city" class="ks-select w-full" aria-label="Chọn thành phố">
                        <option value="">Mọi thành phố</option>
                        <c:forEach var="cName" items="${lstCity}">
                            <option value="<c:out value='${cName}'/>"><c:out value="${cName}"/></option>
                        </c:forEach>
                    </select>

                    <button type="submit" class="ks-btn ks-btn-peak ks-btn-lg font-display uppercase tracking-wider text-base">
                        <i data-lucide="search" class="w-4 h-4"></i>
                        <span>TÌM SÂN NGAY</span>
                    </button>
                </div>
            </form>

            <%-- HORIZONTAL SCOREBOARD STRIP --%>
            <div class="grid grid-cols-2 lg:grid-cols-4 gap-2.5 pt-2 ks-num">
                <div class="rounded-xl bg-white/10 border border-white/15 backdrop-blur-sm px-3.5 py-2.5 text-left">
                    <div class="text-[11px] uppercase tracking-wider text-slate-300 font-semibold">Khung giờ mở cửa</div>
                    <div class="font-display text-xl font-extrabold text-white mt-0.5">05:00 – 23:00</div>
                </div>
                <div class="rounded-xl bg-orange-500/15 border border-orange-400/35 backdrop-blur-sm px-3.5 py-2.5 text-left">
                    <div class="text-[11px] uppercase tracking-wider text-orange-300 font-semibold flex items-center gap-1">
                        <i data-lucide="flame" class="w-3.5 h-3.5"></i> Giờ vàng cao điểm
                    </div>
                    <div class="font-display text-xl font-extrabold text-orange-200 mt-0.5">17:00 – 21:00</div>
                </div>
                <div class="rounded-xl bg-emerald-500/15 border border-emerald-400/35 backdrop-blur-sm px-3.5 py-2.5 text-left">
                    <div class="text-[11px] uppercase tracking-wider text-emerald-300 font-semibold">Hoàn cọc linh hoạt</div>
                    <div class="font-display text-xl font-extrabold text-white mt-0.5">100% trước 12h</div>
                </div>
                <div class="rounded-xl bg-white/10 border border-white/15 backdrop-blur-sm px-3.5 py-2.5 text-left">
                    <div class="text-[11px] uppercase tracking-wider text-slate-300 font-semibold">Đổi lịch miễn phí</div>
                    <div class="font-display text-xl font-extrabold text-white mt-0.5">Còn trên 6 giờ</div>
                </div>
            </div>
        </div>
    </div>
</section>

<div class="mx-auto w-full max-w-7xl px-4 lg:px-8 py-10 space-y-14">

    <%-- SÂN NỔI BẬT / ĐÁNH GIÁ CAO --%>
    <section>
        <div class="flex flex-wrap items-end justify-between gap-3 mb-6">
            <div>
                <div class="text-xs font-bold uppercase tracking-widest text-[#F97316] flex items-center gap-1.5">
                    <i data-lucide="trophy" class="w-4 h-4"></i> Top Rated Pitches
                </div>
                <h2 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight mt-0.5">
                    Sân nổi bật &amp; Đánh giá cao
                </h2>
            </div>
            <a href="${ctx}/fields?sort=rating" class="ks-btn ks-btn-outline ks-btn-sm">
                <span>Xem tất cả sân</span>
                <i data-lucide="arrow-right" class="w-4 h-4"></i>
            </a>
        </div>

        <c:choose>
            <c:when test="${empty lstTopRated}">
                <div class="ks-card p-8 text-center text-[var(--ks-text-muted)]">
                    Chưa có sân nào được duyệt. Hãy quay lại sau nhé.
                </div>
            </c:when>
            <c:otherwise>
                <div class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
                    <c:forEach var="f" items="${lstTopRated}">
                        <t:field-card field="${f}"/>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </section>

    <%-- ĐẶT SÂN TRONG 3 BƯỚC --%>
    <section class="ks-card p-6 sm:p-8 relative overflow-hidden">
        <div class="flex flex-col lg:flex-row lg:items-center justify-between gap-4 mb-6">
            <div>
                <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Matchday Workflow</div>
                <h2 class="font-display text-3xl font-extrabold uppercase tracking-tight mt-0.5">
                    Đặt sân nhanh chỉ trong 3 bước
                </h2>
            </div>
            <a href="${ctx}/fields" class="ks-btn ks-btn-primary ks-btn-sm self-start lg:self-auto">
                <i data-lucide="calendar-search" class="w-4 h-4"></i> Chọn sân ngay
            </a>
        </div>

        <div class="grid gap-4 md:grid-cols-3">
            <div class="rounded-xl p-5 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] relative">
                <div class="flex items-center justify-between mb-3">
                    <span class="w-10 h-10 rounded-lg bg-[#16A34A] text-white font-display text-xl font-extrabold flex items-center justify-center ks-num">01</span>
                    <i data-lucide="grid-3x3" class="w-5 h-5 text-[#16A34A]"></i>
                </div>
                <h3 class="font-bold text-base mb-1">Chọn sân &amp; ô giờ trống 30 phút</h3>
                <p class="text-sm text-[var(--ks-text-muted)]">
                    Lưới lịch 05:00–23:00 hiển thị rõ ô đã đặt, ô giờ vàng 17h–21h và tự tính tiền từng block 30 phút.
                </p>
            </div>
            <div class="rounded-xl p-5 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] relative">
                <div class="flex items-center justify-between mb-3">
                    <span class="w-10 h-10 rounded-lg bg-[#0B1220] text-white font-display text-xl font-extrabold flex items-center justify-center ks-num">02</span>
                    <i data-lucide="list-checks" class="w-5 h-5 text-[#16A34A]"></i>
                </div>
                <h3 class="font-bold text-base mb-1">Chốt dịch vụ &amp; đặt lịch cố định</h3>
                <p class="text-sm text-[var(--ks-text-muted)]">
                    Chọn thêm nước uống, áo bib, trọng tài hoặc đặt cố định hàng tuần tối đa 8 buổi chỉ với một lần xác nhận.
                </p>
            </div>
            <div class="rounded-xl p-5 bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] relative">
                <div class="flex items-center justify-between mb-3">
                    <span class="w-10 h-10 rounded-lg bg-[#F97316] text-white font-display text-xl font-extrabold flex items-center justify-center ks-num">03</span>
                    <i data-lucide="qr-code" class="w-5 h-5 text-[#F97316]"></i>
                </div>
                <h3 class="font-bold text-base mb-1">Thanh toán VietQR &amp; giữ sân tức thì</h3>
                <p class="text-sm text-[var(--ks-text-muted)]">
                    Giao dịch được khóa nguyên tử chống trùng lịch 100%, nhận mã đơn <span class="font-mono font-semibold">SANxxxx</span> ngay lập tức.
                </p>
            </div>
        </div>
    </section>

    <%-- SÂN THEO LOẠI (5 / 7 / 11) --%>
    <section>
        <div class="mb-6">
            <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Pitch Categories</div>
            <h2 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight mt-0.5">
                Chọn sân theo quy mô đội bóng
            </h2>
        </div>

        <div class="grid gap-5 md:grid-cols-3">
            <a href="${ctx}/fields?size=5" class="group relative rounded-xl overflow-hidden border border-[var(--ks-border)] shadow-md min-h-[220px] flex items-end bg-[#0B1220]">
                <img src="${ctx}/assets/img/fields/pitch-1.jpg" alt="Sân bóng đá 5 người"
                     class="absolute inset-0 w-full h-full object-cover group-hover:scale-105 transition-transform duration-300 opacity-75">
                <div class="absolute inset-0 bg-gradient-to-t from-[#0B1220] via-[#0B1220]/55 to-transparent"></div>
                <div class="relative z-10 p-5 w-full flex items-end justify-between gap-3">
                    <div>
                        <span class="ks-badge-metal ks-badge-metal-5 mb-2">5 vs 5</span>
                        <h3 class="font-display text-2xl font-extrabold uppercase text-white">Sân 5 người</h3>
                        <p class="text-xs text-slate-300 mt-0.5">Nhịp độ nhanh, kèo phủi sau giờ làm</p>
                    </div>
                    <span class="w-9 h-9 rounded-lg bg-[#16A34A] text-white flex items-center justify-center shrink-0 group-hover:translate-x-1 transition-transform">
                        <i data-lucide="arrow-right" class="w-4 h-4"></i>
                    </span>
                </div>
            </a>

            <a href="${ctx}/fields?size=7" class="group relative rounded-xl overflow-hidden border border-[var(--ks-border)] shadow-md min-h-[220px] flex items-end bg-[#0B1220]">
                <img src="${ctx}/assets/img/fields/pitch-4.jpg" alt="Sân bóng đá 7 người"
                     class="absolute inset-0 w-full h-full object-cover group-hover:scale-105 transition-transform duration-300 opacity-75">
                <div class="absolute inset-0 bg-gradient-to-t from-[#0B1220] via-[#0B1220]/55 to-transparent"></div>
                <div class="relative z-10 p-5 w-full flex items-end justify-between gap-3">
                    <div>
                        <span class="ks-badge-metal ks-badge-metal-7 mb-2">7 vs 7</span>
                        <h3 class="font-display text-2xl font-extrabold uppercase text-white">Sân 7 người</h3>
                        <p class="text-xs text-slate-300 mt-0.5">Phổ biến nhất cho đội công ty &amp; giải phủi</p>
                    </div>
                    <span class="w-9 h-9 rounded-lg bg-[#16A34A] text-white flex items-center justify-center shrink-0 group-hover:translate-x-1 transition-transform">
                        <i data-lucide="arrow-right" class="w-4 h-4"></i>
                    </span>
                </div>
            </a>

            <a href="${ctx}/fields?size=11" class="group relative rounded-xl overflow-hidden border border-[var(--ks-border)] shadow-md min-h-[220px] flex items-end bg-[#0B1220]">
                <img src="${ctx}/assets/img/fields/pitch-6.jpg" alt="Sân bóng đá 11 người"
                     class="absolute inset-0 w-full h-full object-cover group-hover:scale-105 transition-transform duration-300 opacity-75">
                <div class="absolute inset-0 bg-gradient-to-t from-[#0B1220] via-[#0B1220]/55 to-transparent"></div>
                <div class="relative z-10 p-5 w-full flex items-end justify-between gap-3">
                    <div>
                        <span class="ks-badge-metal ks-badge-metal-11 mb-2">11 vs 11</span>
                        <h3 class="font-display text-2xl font-extrabold uppercase text-white">Sân 11 người</h3>
                        <p class="text-xs text-slate-300 mt-0.5">Sân tiêu chuẩn thi đấu, không gian rộng lớn</p>
                    </div>
                    <span class="w-9 h-9 rounded-lg bg-[#F97316] text-white flex items-center justify-center shrink-0 group-hover:translate-x-1 transition-transform">
                        <i data-lucide="arrow-right" class="w-4 h-4"></i>
                    </span>
                </div>
            </a>
        </div>
    </section>

    <%-- SÂN MỚI LÊN SÀN --%>
    <section>
        <div class="flex flex-wrap items-end justify-between gap-3 mb-6">
            <div>
                <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A] flex items-center gap-1.5">
                    <i data-lucide="sparkles" class="w-4 h-4"></i> Fresh Turf
                </div>
                <h2 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight mt-0.5">
                    Sân mới lên sàn
                </h2>
            </div>
            <a href="${ctx}/fields" class="ks-btn ks-btn-outline ks-btn-sm">
                <span>Khám phá thêm</span>
                <i data-lucide="arrow-right" class="w-4 h-4"></i>
            </a>
        </div>
        <div class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
            <c:forEach var="f" items="${lstField}">
                <t:field-card field="${f}"/>
            </c:forEach>
        </div>
    </section>

    <%-- CTA CHỦ SÂN --%>
    <section class="relative overflow-hidden rounded-2xl bg-gradient-to-r from-[#0B1220] via-[#0A3628] to-[#064E3B] text-white border border-emerald-500/30 p-6 sm:p-10 shadow-xl">
        <div class="absolute inset-0 ks-tactical-grid pointer-events-none"></div>
        <div class="relative z-10 flex flex-col lg:flex-row lg:items-center justify-between gap-6">
            <div class="max-w-2xl space-y-2">
                <div class="inline-flex items-center gap-1.5 text-xs font-bold uppercase tracking-widest text-[#22C55E]">
                    <i data-lucide="shield-check" class="w-4 h-4"></i> Dành cho Chủ sân bóng
                </div>
                <h3 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">
                    Bạn có sân bóng cho thuê? Vận hành tự động cùng Kèo Sân
                </h3>
                <p class="text-sm sm:text-base text-slate-300">
                    Đăng sân miễn phí, cấu hình giá giờ thường &amp; giờ vàng, bán thêm dịch vụ đi kèm và khóa lịch bảo trì chống trùng 100%.
                </p>
            </div>
            <div class="flex flex-wrap gap-3 shrink-0">
                <a href="${ctx}/owner/fields/form" class="ks-btn ks-btn-peak ks-btn-lg font-display uppercase tracking-wider text-base">
                    <i data-lucide="plus-circle" class="w-5 h-5"></i> Đăng sân ngay
                </a>
                <a href="${ctx}/fields" class="ks-btn ks-btn-outline ks-btn-lg !text-white !border-white/25 hover:!bg-white/10">
                    Xem danh sách sân
                </a>
            </div>
        </div>
    </section>

</div>

<jsp:include page="layout/footer.jsp"/>
