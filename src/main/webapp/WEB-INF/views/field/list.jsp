<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<jsp:include page="../layout/header.jsp"/>

<div class="flex flex-wrap items-end justify-between gap-3 mb-5">
    <div>
        <h1 class="text-3xl font-extrabold">Tìm sân</h1>
        <p class="opacity-70">Tìm thấy <b>${total}</b> sân phù hợp</p>
    </div>
</div>

<div class="grid gap-6 lg:grid-cols-[280px_1fr] items-start">
    <%-- Bộ lọc bên trái --%>
    <aside class="card bg-base-100 shadow-sm">
        <form method="get" action="${pageContext.request.contextPath}/fields" class="card-body gap-4">
            <h2 class="font-bold flex items-center gap-2"><i data-lucide="sliders-horizontal" class="w-5 h-5"></i> Bộ lọc</h2>

            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Từ khóa</span></label>
                <input type="text" name="keyword" value="${keyword}" placeholder="Tên sân, địa chỉ..."
                       class="input input-bordered w-full">
            </div>

            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Loại sân</span></label>
                <div class="flex gap-2">
                    <label class="flex items-center gap-1 cursor-pointer">
                        <input type="radio" name="size" value="" class="radio radio-primary radio-sm" ${empty size ? 'checked' : ''}> Tất cả
                    </label>
                    <label class="flex items-center gap-1 cursor-pointer">
                        <input type="radio" name="size" value="5" class="radio radio-primary radio-sm" ${size == '5' ? 'checked' : ''}> 5
                    </label>
                    <label class="flex items-center gap-1 cursor-pointer">
                        <input type="radio" name="size" value="7" class="radio radio-primary radio-sm" ${size == '7' ? 'checked' : ''}> 7
                    </label>
                    <label class="flex items-center gap-1 cursor-pointer">
                        <input type="radio" name="size" value="11" class="radio radio-primary radio-sm" ${size == '11' ? 'checked' : ''}> 11
                    </label>
                </div>
            </div>

            <div x-data='{
                    cityMap: ${empty cityDistrictJson ? "{}" : cityDistrictJson},
                    selectedCity: "${fn:escapeXml(city)}",
                    selectedDistrict: "${fn:escapeXml(district)}",
                    get districts() {
                        return this.selectedCity && this.cityMap[this.selectedCity] ? this.cityMap[this.selectedCity] : [];
                    }
                 }'
                 class="space-y-4">
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Thành phố / Tỉnh</span></label>
                    <select name="city"
                            x-model="selectedCity"
                            @change="selectedDistrict = ''"
                            class="select select-bordered w-full">
                        <option value="">Mọi thành phố</option>
                        <c:forEach var="entry" items="${cityDistrictMap}">
                            <option value="<c:out value='${entry.key}'/>" ${city == entry.key ? 'selected' : ''}>
                                <c:out value="${entry.key}"/>
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Quận / huyện</span></label>
                    <select name="district"
                            x-model="selectedDistrict"
                            :disabled="!selectedCity"
                            :class="!selectedCity ? 'select select-bordered w-full bg-base-200 opacity-60 cursor-not-allowed' : 'select select-bordered w-full'">
                        <option value="" x-text="selectedCity ? 'Tất cả quận / huyện' : '-- Chọn thành phố trước --'"></option>
                        <template x-for="d in districts" :key="d">
                            <option :value="d" x-text="d" :selected="d === selectedDistrict"></option>
                        </template>
                    </select>
                </div>
            </div>

            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Giá thường tối đa (đ/giờ)</span></label>
                <input type="number" name="maxPrice" value="${maxPrice}" min="0" step="50000"
                       placeholder="Ví dụ: 400000" class="input input-bordered w-full">
            </div>

            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Điểm đánh giá tối thiểu</span></label>
                <select name="minRating" class="select select-bordered w-full">
                    <option value="" ${empty minRating ? 'selected' : ''}>Mọi điểm</option>
                    <option value="3" ${minRating == '3' ? 'selected' : ''}>Từ 3 sao</option>
                    <option value="4" ${minRating == '4' ? 'selected' : ''}>Từ 4 sao</option>
                    <option value="4.5" ${minRating == '4.5' ? 'selected' : ''}>Từ 4.5 sao</option>
                </select>
            </div>

            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Sắp xếp</span></label>
                <select name="sort" class="select select-bordered w-full">
                    <option value="newest" ${sort == 'newest' || empty sort ? 'selected' : ''}>Mới nhất</option>
                    <option value="rating" ${sort == 'rating' ? 'selected' : ''}>Điểm cao nhất</option>
                    <option value="priceAsc" ${sort == 'priceAsc' ? 'selected' : ''}>Giá thấp đến cao</option>
                    <option value="priceDesc" ${sort == 'priceDesc' ? 'selected' : ''}>Giá cao đến thấp</option>
                </select>
            </div>

            <button type="submit" class="btn btn-primary w-full">
                <i data-lucide="search" class="w-4 h-4"></i> Lọc sân
            </button>
            <a href="${pageContext.request.contextPath}/fields" class="btn btn-ghost w-full">Xóa bộ lọc</a>
        </form>
    </aside>

    <%-- Lưới thẻ sân --%>
    <section>
        <c:if test="${empty lstField}">
            <div class="card bg-base-100 shadow-sm">
                <div class="card-body items-center text-center py-12">
                    <i data-lucide="search-x" class="w-12 h-12 opacity-40"></i>
                    <p class="font-semibold">Không tìm thấy sân nào khớp bộ lọc</p>
                    <p class="opacity-70 text-sm">Thử nới lỏng điều kiện lọc hoặc hỏi trợ lý Kèo Sân ở góc phải màn hình.</p>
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
