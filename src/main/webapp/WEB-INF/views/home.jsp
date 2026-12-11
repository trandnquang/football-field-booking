<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<jsp:include page="layout/header.jsp"/>

<%-- Hero + thanh tìm kiếm --%>
<section class="hero bg-primary text-primary-content rounded-box px-6 py-12 mb-8">
    <div class="hero-content text-center flex-col max-w-3xl">
        <h1 class="text-4xl lg:text-5xl font-extrabold leading-tight">Tìm sân trống, chốt kèo trong 2 phút</h1>
        <p class="opacity-90">Xem lịch trống thật, giá giờ vàng rõ ràng và đánh giá từ đội đã đá. Không cần gọi điện, không sợ trùng lịch.</p>
        <form action="${pageContext.request.contextPath}/fields" method="get"
              class="bg-base-100 text-base-content rounded-box p-3 w-full grid gap-2 sm:grid-cols-[1fr_auto_auto_auto] shadow-lg"
              x-data='{
                  query: "",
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
            <div class="relative w-full">
                <label class="input input-bordered flex items-center gap-2 w-full">
                    <i data-lucide="search" class="w-4 h-4 opacity-50"></i>
                    <input type="text" name="keyword" x-model="query"
                           @focus="open = true" @input="open = true"
                           autocomplete="off"
                           class="grow" placeholder="Tên sân, quận, địa chỉ...">
                </label>
                <ul x-show="open && matches.length > 0" x-cloak
                    class="menu bg-base-100 border border-base-300 rounded-box shadow-lg absolute left-0 right-0 mt-1 z-50 p-1 text-left">
                    <template x-for="m in matches" :key="m.id">
                        <li>
                            <a :href="'${pageContext.request.contextPath}/fields/detail?id=' + m.id"
                               class="flex items-center justify-between gap-2 py-2">
                                <span class="truncate">
                                    <b x-text="m.name"></b>
                                    <span class="text-xs opacity-65 block" x-text="(m.district ? m.district + ', ' : '') + m.city"></span>
                                </span>
                                <span class="badge badge-primary badge-sm shrink-0" x-text="'Sân ' + m.size"></span>
                            </a>
                        </li>
                    </template>
                </ul>
            </div>
            <select name="size" class="select select-bordered w-full sm:w-auto">
                <option value="">Mọi loại sân</option>
                <option value="5">Sân 5</option>
                <option value="7">Sân 7</option>
                <option value="11">Sân 11</option>
            </select>
            <select name="city" class="select select-bordered w-full sm:w-auto">
                <option value="">Mọi thành phố</option>
                <c:forEach var="cName" items="${lstCity}">
                    <option value="<c:out value='${cName}'/>"><c:out value="${cName}"/></option>
                </c:forEach>
            </select>
            <button type="submit" class="btn btn-accent text-accent-content">
                <i data-lucide="search" class="w-4 h-4"></i> Tìm sân
            </button>
        </form>
        <div class="flex flex-wrap justify-center gap-2 text-sm">
            <span class="badge badge-outline border-primary-content/50 text-primary-content">Mở cửa 05:00–23:00</span>
            <span class="badge badge-outline border-primary-content/50 text-primary-content">Giờ vàng 17:00–21:00</span>
            <span class="badge badge-outline border-primary-content/50 text-primary-content">Hủy trước 12h hoàn 100%</span>
        </div>
    </div>
</section>

<%-- Sân được đánh giá cao --%>
<section class="mb-10">
    <div class="flex items-end justify-between mb-4">
        <h2 class="text-2xl font-bold flex items-center gap-2">
            <i data-lucide="star" class="w-6 h-6 text-accent"></i> Sân được đánh giá cao
        </h2>
        <a href="${pageContext.request.contextPath}/fields?sort=rating" class="link link-primary text-sm">Xem tất cả</a>
    </div>
    <div class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
        <c:forEach var="f" items="${lstTopRated}">
            <t:field-card field="${f}"/>
        </c:forEach>
    </div>
    <c:if test="${empty lstTopRated}">
        <div class="alert">Chưa có sân nào. Hãy quay lại sau nhé.</div>
    </c:if>
</section>

<%-- Sân mới nhất --%>
<section class="mb-10">
    <div class="flex items-end justify-between mb-4">
        <h2 class="text-2xl font-bold flex items-center gap-2">
            <i data-lucide="sparkles" class="w-6 h-6 text-primary"></i> Sân mới lên sàn
        </h2>
        <a href="${pageContext.request.contextPath}/fields" class="link link-primary text-sm">Xem tất cả</a>
    </div>
    <div class="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
        <c:forEach var="f" items="${lstField}">
            <t:field-card field="${f}"/>
        </c:forEach>
    </div>
</section>

<%-- Mời chủ sân --%>
<section class="card bg-base-100 shadow-sm mb-4">
    <div class="card-body flex-col sm:flex-row items-center gap-4">
        <div class="flex-1">
            <h3 class="text-xl font-bold">Bạn có sân bóng cho thuê?</h3>
            <p class="opacity-70">Đăng sân lên Kèo Sân để người chơi tự đặt lịch, giảm hẳn cảnh nhắn tin qua lại và trùng lịch.</p>
        </div>
        <a href="${pageContext.request.contextPath}/owner/fields/form" class="btn btn-accent text-accent-content">
            <i data-lucide="plus-circle" class="w-5 h-5"></i> Đăng sân ngay
        </a>
    </div>
</section>

<jsp:include page="layout/footer.jsp"/>
