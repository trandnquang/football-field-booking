<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="owner" active="field-form">

<div class="max-w-3xl mx-auto">
    <form method="post" action="${pageContext.request.contextPath}/owner/fields/form" class="card bg-base-100 shadow-sm">
        <div class="card-body gap-4">
            <h1 class="text-2xl font-extrabold">${empty field.id ? 'Đăng sân mới' : 'Sửa thông tin sân'}</h1>
            <c:if test="${empty field.id}">
                <div class="alert alert-info py-2 text-sm">Sân mới sẽ ở trạng thái chờ Admin duyệt trước khi hiện công khai.</div>
            </c:if>
            <input type="hidden" name="id" value="${field.id}">

            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Tên sân *</span></label>
                <input type="text" name="name" value="${field.name}" required maxlength="150" class="input input-bordered w-full" placeholder="Ví dụ: Sân bóng Cầu Giấy 1">
            </div>

            <div class="grid gap-4 sm:grid-cols-2">
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Loại sân *</span></label>
                    <select name="size" class="select select-bordered w-full">
                        <option value="5" ${field.size == 5 ? 'selected' : ''}>Sân 5 người</option>
                        <option value="7" ${field.size == 7 ? 'selected' : ''}>Sân 7 người</option>
                        <option value="11" ${field.size == 11 ? 'selected' : ''}>Sân 11 người</option>
                    </select>
                </div>
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Mặt sân</span></label>
                    <input type="text" name="surface" value="${empty field.surface ? 'Cỏ nhân tạo' : field.surface}" class="input input-bordered w-full">
                </div>
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Giá thường (đ/giờ) *</span></label>
                    <input type="number" name="priceNormal" value="${field.priceNormal}" required min="1" step="10000" class="input input-bordered w-full" placeholder="300000">
                </div>
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Giá giờ vàng 17:00–21:00 (đ/giờ) *</span></label>
                    <input type="number" name="pricePeak" value="${field.pricePeak}" required min="1" step="10000" class="input input-bordered w-full" placeholder="500000">
                </div>
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Địa chỉ</span></label>
                    <input type="text" name="address" value="${field.address}" class="input input-bordered w-full" placeholder="Số 1 Cầu Giấy">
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
                    <div class="form-control">
                        <label class="label"><span class="label-text font-medium">Thành phố / Tỉnh</span></label>
                        <select name="city" x-model="selectedCity" @change="selectedDistrict = ''" class="select select-bordered w-full">
                            <option value="">-- Chọn thành phố --</option>
                            <c:forEach var="entry" items="${cityDistrictMap}">
                                <option value="<c:out value='${entry.key}'/>" ${field.city == entry.key ? 'selected' : ''}>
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
                            <option value="" x-text="selectedCity ? '-- Chọn quận / huyện --' : '-- Chọn thành phố trước --'"></option>
                            <template x-for="d in districts" :key="d">
                                <option :value="d" x-text="d" :selected="d === selectedDistrict"></option>
                            </template>
                        </select>
                    </div>
                </div>
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Trạng thái</span></label>
                    <select name="status" class="select select-bordered w-full">
                        <option value="ACTIVE" ${field.status == 'ACTIVE' || empty field.status ? 'selected' : ''}>Đang hoạt động</option>
                        <option value="MAINTENANCE" ${field.status == 'MAINTENANCE' ? 'selected' : ''}>Bảo trì</option>
                        <option value="INACTIVE" ${field.status == 'INACTIVE' ? 'selected' : ''}>Tạm ẩn</option>
                    </select>
                </div>
            </div>

            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Link ảnh sân</span></label>
                <input type="url" name="imageUrl" value="${field.imageUrl}" class="input input-bordered w-full" placeholder="https://...">
                <label class="label"><span class="label-text-alt opacity-70">Dán link ảnh công khai. Nếu link lỗi, web tự hiện ảnh dự phòng.</span></label>
            </div>

            <div class="grid gap-4 sm:grid-cols-2">
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Vĩ độ (tùy chọn)</span></label>
                    <input type="number" step="any" name="latitude" value="${field.latitude}" class="input input-bordered w-full" placeholder="21.0285">
                </div>
                <div class="form-control">
                    <label class="label"><span class="label-text font-medium">Kinh độ (tùy chọn)</span></label>
                    <input type="number" step="any" name="longitude" value="${field.longitude}" class="input input-bordered w-full" placeholder="105.8542">
                </div>
            </div>

            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Mô tả sân</span></label>
                <textarea name="description" rows="4" class="textarea textarea-bordered w-full" placeholder="Mặt cỏ, đèn, bãi xe, phòng thay đồ..."><c:out value="${field.description}"/></textarea>
            </div>

            <div class="flex gap-2">
                <button type="submit" class="btn btn-primary btn-lg">Lưu sân</button>
                <a href="${pageContext.request.contextPath}/owner/fields" class="btn btn-ghost btn-lg">Hủy</a>
            </div>
        </div>
    </form>
</div>

</t:dashboard-layout>
