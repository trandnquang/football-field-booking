<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="field-form">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="max-w-3xl mx-auto">
    <form method="post" action="${ctx}/owner/fields/form" class="ks-card overflow-hidden">
        <div class="px-6 py-4 bg-[#0B1220] text-white">
            <div class="text-[11px] font-bold uppercase tracking-widest text-[#22C55E]">Field Configuration</div>
            <h1 class="font-display text-2xl sm:text-3xl font-extrabold uppercase tracking-tight">
                ${empty field.id ? 'Đăng sân mới' : 'Sửa thông tin sân'}
            </h1>
        </div>

        <div class="p-6 space-y-5">
            <c:if test="${empty field.id}">
                <div class="rounded-xl p-3.5 bg-sky-500/10 border border-sky-500/30 text-sm text-sky-700 dark:text-sky-300 flex items-center gap-2">
                    <i data-lucide="info" class="w-4 h-4 shrink-0"></i>
                    <span>Sân mới sẽ ở trạng thái chờ Admin duyệt trước khi hiển thị công khai.</span>
                </div>
            </c:if>

            <input type="hidden" name="id" value="${field.id}">

            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Tên sân *</label>
                <input type="text" name="name" value="<c:out value='${field.name}'/>" required maxlength="150"
                       class="ks-input w-full" placeholder="Ví dụ: Sân bóng Cầu Giấy 1">
            </div>

            <div class="grid gap-4 sm:grid-cols-2">
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Loại sân *</label>
                    <select name="size" class="ks-select w-full">
                        <option value="5" ${field.size == 5 ? 'selected' : ''}>Sân 5 người</option>
                        <option value="7" ${field.size == 7 ? 'selected' : ''}>Sân 7 người</option>
                        <option value="11" ${field.size == 11 ? 'selected' : ''}>Sân 11 người</option>
                    </select>
                </div>
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Mặt sân</label>
                    <input type="text" name="surface" value="<c:out value='${empty field.surface ? "Cỏ nhân tạo" : field.surface}'/>" class="ks-input w-full">
                </div>
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Giá thường (đ/giờ) *</label>
                    <input type="number" name="priceNormal" value="${field.priceNormal}" required min="1" step="10000" class="ks-input w-full ks-num" placeholder="300000">
                </div>
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Giá giờ vàng 17:00–21:00 (đ/giờ) *</label>
                    <input type="number" name="pricePeak" value="${field.pricePeak}" required min="1" step="10000" class="ks-input w-full ks-num" placeholder="500000">
                </div>
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Địa chỉ</label>
                    <input type="text" name="address" value="<c:out value='${field.address}'/>" class="ks-input w-full" placeholder="Số 1 Cầu Giấy">
                </div>
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Trạng thái</label>
                    <select name="status" class="ks-select w-full">
                        <option value="ACTIVE" ${field.status == 'ACTIVE' || empty field.status ? 'selected' : ''}>Đang hoạt động</option>
                        <option value="MAINTENANCE" ${field.status == 'MAINTENANCE' ? 'selected' : ''}>Bảo trì</option>
                        <option value="INACTIVE" ${field.status == 'INACTIVE' ? 'selected' : ''}>Tạm ẩn</option>
                    </select>
                </div>

                <div class="sm:col-span-2 grid gap-4 sm:grid-cols-2"
                     x-data='{
                        cityMap: ${empty cityDistrictJson ? "{}" : cityDistrictJson},
                        selectedCity: "${fn:escapeXml(empty field.city ? "Hà Nội" : field.city)}",
                        selectedDistrict: "${fn:escapeXml(field.district)}",
                        get districts() {
                            return this.selectedCity && this.cityMap[this.selectedCity] ? this.cityMap[this.selectedCity] : [];
                        }
                     }'>
                    <div>
                        <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Thành phố / Tỉnh</label>
                        <select name="city" x-model="selectedCity" @change="selectedDistrict = ''" class="ks-select w-full">
                            <option value="">-- Chọn thành phố --</option>
                            <c:forEach var="entry" items="${cityDistrictMap}">
                                <option value="<c:out value='${entry.key}'/>" ${field.city == entry.key ? 'selected' : ''}>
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
                            <option value="" x-text="selectedCity ? '-- Chọn quận / huyện --' : '-- Chọn thành phố trước --'"></option>
                            <template x-for="d in districts" :key="d">
                                <option :value="d" x-text="d" :selected="d === selectedDistrict"></option>
                            </template>
                        </select>
                    </div>
                </div>
            </div>

            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Link ảnh sân</label>
                <input type="url" name="imageUrl" value="<c:out value='${field.imageUrl}'/>" class="ks-input w-full" placeholder="https://...">
                <p class="text-xs text-[var(--ks-text-muted)] mt-1">Dán link ảnh công khai. Nếu bỏ trống hoặc link lỗi, web tự hiển thị ảnh sân bóng chất lượng cao nội bộ.</p>
            </div>

            <div class="grid gap-4 sm:grid-cols-2">
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Vĩ độ (tùy chọn)</label>
                    <input type="number" step="any" name="latitude" value="${field.latitude}" class="ks-input w-full ks-num" placeholder="21.0285">
                </div>
                <div>
                    <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Kinh độ (tùy chọn)</label>
                    <input type="number" step="any" name="longitude" value="${field.longitude}" class="ks-input w-full ks-num" placeholder="105.8542">
                </div>
            </div>

            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Mô tả sân</label>
                <textarea name="description" rows="4" class="ks-textarea w-full" placeholder="Mặt cỏ, đèn, bãi xe, phòng thay đồ..."><c:out value="${field.description}"/></textarea>
            </div>

            <div class="flex flex-wrap gap-2.5 pt-2">
                <button type="submit" class="ks-btn ks-btn-primary ks-btn-lg">Lưu sân</button>
                <a href="${ctx}/owner/fields" class="ks-btn ks-btn-outline ks-btn-lg">Hủy</a>
            </div>
        </div>
    </form>
</div>

</t:dashboard-layout>
