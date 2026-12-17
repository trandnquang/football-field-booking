<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<%-- HEADER BANNER GỌN + QUICK CHIPS --%>
<section class="relative overflow-hidden rounded-2xl bg-[#0B1220] text-white border border-white/10 p-5 sm:p-7 mb-6 shadow-lg">
    <div class="absolute inset-0 bg-gradient-to-r from-[#0B1220] via-[#0B1220]/90 to-[#064E3B]/75 pointer-events-none"></div>
    <div class="absolute inset-0 ks-tactical-grid pointer-events-none"></div>

    <div class="relative z-10 flex flex-col lg:flex-row lg:items-end justify-between gap-4">
        <div>
            <nav class="text-xs text-slate-400 flex items-center gap-1.5 mb-2" aria-label="Breadcrumb">
                <a href="${ctx}/home" class="hover:text-white transition-colors">Trang chủ</a>
                <i data-lucide="chevron-right" class="w-3.5 h-3.5"></i>
                <span class="text-emerald-400 font-semibold">Tìm sân</span>
            </nav>
            <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">
                Danh sách sân bóng
            </h1>
        </div>

        <div class="inline-flex items-center gap-3 px-4 py-2.5 rounded-xl bg-white/10 border border-white/15 backdrop-blur-sm self-start lg:self-auto">
            <span class="w-2.5 h-2.5 rounded-full bg-[#22C55E]"></span>
            <div class="text-sm">
                Tìm thấy <span class="font-display text-2xl font-extrabold text-[#22C55E] ks-num mx-0.5">${total}</span> sân phù hợp
            </div>
        </div>
    </div>

    <%-- Thanh chip lọc nhanh (ánh xạ trực tiếp tham số của FieldListServlet) --%>
    <div class="relative z-10 mt-5 pt-4 border-t border-white/10 flex flex-wrap items-center gap-2">
        <span class="text-xs font-semibold text-slate-400 uppercase tracking-wider mr-1">Lọc nhanh:</span>

        <a href="${ctx}/fields"
           class="px-3 py-1.5 rounded-full text-xs font-semibold border transition-colors ${empty size && empty minRating && empty maxPrice && (empty sort || sort == 'newest') ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-white/5 text-slate-200 border-white/15 hover:bg-white/10'}">
            Tất cả
        </a>
        <a href="${ctx}/fields?size=5"
           class="px-3 py-1.5 rounded-full text-xs font-semibold border transition-colors ${size == '5' ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-white/5 text-slate-200 border-white/15 hover:bg-white/10'}">
            Sân 5
        </a>
        <a href="${ctx}/fields?size=7"
           class="px-3 py-1.5 rounded-full text-xs font-semibold border transition-colors ${size == '7' ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-white/5 text-slate-200 border-white/15 hover:bg-white/10'}">
            Sân 7
        </a>
        <a href="${ctx}/fields?size=11"
           class="px-3 py-1.5 rounded-full text-xs font-semibold border transition-colors ${size == '11' ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-white/5 text-slate-200 border-white/15 hover:bg-white/10'}">
            Sân 11
        </a>
        <a href="${ctx}/fields?minRating=4"
           class="px-3 py-1.5 rounded-full text-xs font-semibold border transition-colors inline-flex items-center gap-1 ${minRating == '4' ? 'bg-[#F97316] text-white border-[#F97316]' : 'bg-white/5 text-slate-200 border-white/15 hover:bg-white/10'}">
            <i data-lucide="star" class="w-3 h-3 fill-current text-amber-300"></i> Đánh giá &ge; 4★
        </a>
        <a href="${ctx}/fields?maxPrice=350000"
           class="px-3 py-1.5 rounded-full text-xs font-semibold border transition-colors ks-num ${maxPrice == '350000' ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-white/5 text-slate-200 border-white/15 hover:bg-white/10'}">
            Giá mềm &le; 350k
        </a>
        <a href="${ctx}/fields?sort=rating"
           class="px-3 py-1.5 rounded-full text-xs font-semibold border transition-colors ${sort == 'rating' ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-white/5 text-slate-200 border-white/15 hover:bg-white/10'}">
            Điểm cao nhất
        </a>
        <a href="${ctx}/fields?sort=priceAsc"
           class="px-3 py-1.5 rounded-full text-xs font-semibold border transition-colors ${sort == 'priceAsc' ? 'bg-[#16A34A] text-white border-[#16A34A]' : 'bg-white/5 text-slate-200 border-white/15 hover:bg-white/10'}">
            Giá thấp &rarr; cao
        </a>
    </div>
</section>

<div class="grid gap-6 lg:grid-cols-[290px_1fr] items-start" x-data="{ filterOpen: false }">

    <%-- Mobile Filter Toggle --%>
    <div class="lg:hidden flex items-center justify-between gap-2">
        <button type="button" @click="filterOpen = !filterOpen" class="ks-btn ks-btn-outline w-full justify-between">
            <span class="inline-flex items-center gap-2">
                <i data-lucide="sliders-horizontal" class="w-4 h-4 text-[#16A34A]"></i>
                <span>Bộ lọc tìm kiếm</span>
            </span>
            <i data-lucide="chevron-down" class="w-4 h-4 transition-transform" :class="filterOpen ? 'rotate-180' : ''"></i>
        </button>
    </div>

    <%-- SIDEBAR BỘ LỌC STICKY --%>
    <aside :class="filterOpen ? 'block' : 'hidden lg:block'"
           class="ks-card lg:sticky lg:top-20 overflow-hidden">
        <div class="px-5 py-3.5 bg-[var(--ks-surface-alt)] border-b border-[var(--ks-border)] flex items-center justify-between">
            <h2 class="font-display text-lg font-extrabold uppercase tracking-wide flex items-center gap-2">
                <i data-lucide="sliders-horizontal" class="w-4 h-4 text-[#16A34A]"></i> Bộ lọc sân
            </h2>
            <a href="${ctx}/fields" class="text-xs font-semibold text-[#16A34A] hover:underline">Đặt lại</a>
        </div>

        <form method="get" action="${ctx}/fields" class="p-5 space-y-4">
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Từ khóa</label>
                <div class="relative flex items-center">
                    <i data-lucide="search" class="w-4 h-4 text-[var(--ks-text-muted)] absolute left-3 pointer-events-none"></i>
                    <input type="text" name="keyword" value="<c:out value='${keyword}'/>" placeholder="Tên sân, địa chỉ..."
                           class="ks-input w-full pl-9">
                </div>
            </div>

            <%-- Segmented Pill Buttons cho Loại sân --%>
            <div x-data="{ sz: '${fn:escapeXml(size)}' }">
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Loại sân</label>
                <div class="grid grid-cols-4 gap-1.5 p-1 rounded-xl bg-[var(--ks-surface-alt)] border border-[var(--ks-border)]">
                    <label class="cursor-pointer">
                        <input type="radio" name="size" value="" x-model="sz" class="sr-only">
                        <span :class="sz === '' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-[var(--ks-text-secondary)] hover:text-[var(--ks-text)]'"
                              class="block text-center py-1.5 rounded-lg text-xs font-bold transition-colors">Tất cả</span>
                    </label>
                    <label class="cursor-pointer">
                        <input type="radio" name="size" value="5" x-model="sz" class="sr-only">
                        <span :class="sz === '5' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-[var(--ks-text-secondary)] hover:text-[var(--ks-text)]'"
                              class="block text-center py-1.5 rounded-lg text-xs font-bold transition-colors">5</span>
                    </label>
                    <label class="cursor-pointer">
                        <input type="radio" name="size" value="7" x-model="sz" class="sr-only">
                        <span :class="sz === '7' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-[var(--ks-text-secondary)] hover:text-[var(--ks-text)]'"
                              class="block text-center py-1.5 rounded-lg text-xs font-bold transition-colors">7</span>
                    </label>
                    <label class="cursor-pointer">
                        <input type="radio" name="size" value="11" x-model="sz" class="sr-only">
                        <span :class="sz === '11' ? 'bg-[#16A34A] text-white shadow-sm' : 'text-[var(--ks-text-secondary)] hover:text-[var(--ks-text)]'"
                              class="block text-center py-1.5 rounded-lg text-xs font-bold transition-colors">11</span>
                    </label>
                </div>
            </div>

            <%-- Cascade Thành phố / Quận --%>
            <div x-data='{
                    cityMap: ${empty cityDistrictJson ? "{}" : cityDistrictJson},
                    selectedCity: "${fn:escapeXml(city)}",
                    selectedDistrict: "${fn:escapeXml(district)}",
                    get districts() {
                        return this.selectedCity && this.cityMap[this.selectedCity] ? this.cityMap[this.selectedCity] : [];
                    }
                 }'
                 class="space-y-3.5">
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Thành phố / Tỉnh</label>
                    <select name="city"
                            x-model="selectedCity"
                            @change="selectedDistrict = ''"
                            class="ks-select w-full">
                        <option value="">Mọi thành phố</option>
                        <c:forEach var="entry" items="${cityDistrictMap}">
                            <option value="<c:out value='${entry.key}'/>" ${city == entry.key ? 'selected' : ''}>
                                <c:out value="${entry.key}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Quận / Huyện</label>
                    <select name="district"
                            x-model="selectedDistrict"
                            :disabled="!selectedCity"
                            class="ks-select w-full">
                        <option value="" x-text="selectedCity ? 'Tất cả quận / huyện' : '-- Chọn thành phố trước --'"></option>
                        <template x-for="d in districts" :key="d">
                            <option :value="d" x-text="d" :selected="d === selectedDistrict"></option>
                        </template>
                    </select>
                </div>
            </div>

            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Giá thường tối đa (đ/giờ)</label>
                <input type="number" name="maxPrice" value="<c:out value='${maxPrice}'/>" min="0" step="50000"
                       placeholder="Ví dụ: 400000" class="ks-input w-full ks-num">
            </div>

            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Đánh giá tối thiểu</label>
                <select name="minRating" class="ks-select w-full">
                    <option value="" ${empty minRating ? 'selected' : ''}>Mọi điểm</option>
                    <option value="3" ${minRating == '3' ? 'selected' : ''}>Từ 3.0 sao trở lên</option>
                    <option value="4" ${minRating == '4' ? 'selected' : ''}>Từ 4.0 sao trở lên</option>
                    <option value="4.5" ${minRating == '4.5' ? 'selected' : ''}>Từ 4.5 sao trở lên</option>
                </select>
            </div>

            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Sắp xếp theo</label>
                <select name="sort" class="ks-select w-full">
                    <option value="newest" ${sort == 'newest' || empty sort ? 'selected' : ''}>Mới nhất</option>
                    <option value="rating" ${sort == 'rating' ? 'selected' : ''}>Điểm cao nhất</option>
                    <option value="priceAsc" ${sort == 'priceAsc' ? 'selected' : ''}>Giá thấp đến cao</option>
                    <option value="priceDesc" ${sort == 'priceDesc' ? 'selected' : ''}>Giá cao đến thấp</option>
                </select>
            </div>

            <div class="pt-2 space-y-2">
                <button type="submit" class="ks-btn ks-btn-primary w-full justify-center">
                    <i data-lucide="filter" class="w-4 h-4"></i> Áp dụng bộ lọc
                </button>
                <a href="${ctx}/fields" class="ks-btn ks-btn-outline w-full justify-center">
                    Xóa bộ lọc
                </a>
            </div>
        </form>
    </aside>

    <%-- LƯỚI THẺ SÂN --%>
    <section class="min-w-0">
        <c:if test="${empty lstField}">
            <div class="ks-card p-10 text-center space-y-3">
                <div class="w-14 h-14 mx-auto rounded-2xl bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] flex items-center justify-center text-[var(--ks-text-muted)]">
                    <i data-lucide="search-x" class="w-7 h-7"></i>
                </div>
                <h3 class="text-lg font-bold">Không tìm thấy sân nào khớp bộ lọc</h3>
                <p class="text-sm text-[var(--ks-text-muted)] max-w-md mx-auto">
                    Thử nới lỏng điều kiện lọc hoặc hỏi trợ lý AI Kèo Sân ở góc phải màn hình để được gợi ý sân trống nhanh.
                </p>
                <div class="pt-2">
                    <a href="${ctx}/fields" class="ks-btn ks-btn-primary">Xem tất cả sân</a>
                </div>
            </div>
        </c:if>

        <div class="grid gap-5 sm:grid-cols-2 xl:grid-cols-3">
            <c:forEach var="f" items="${lstField}">
                <t:field-card field="${f}"/>
            </c:forEach>
        </div>

        <%-- Phân trang --%>
        <c:url var="pageBaseUrl" value="/fields">
            <c:param name="keyword" value="${keyword}"/>
            <c:param name="size" value="${size}"/>
            <c:param name="district" value="${district}"/>
            <c:param name="city" value="${city}"/>
            <c:param name="maxPrice" value="${maxPrice}"/>
            <c:param name="minRating" value="${minRating}"/>
            <c:param name="sort" value="${sort}"/>
        </c:url>
        <t:pagination page="${page}" totalPages="${totalPages}" baseUrl="${pageBaseUrl}"/>
    </section>
</div>

<jsp:include page="../layout/footer.jsp"/>
