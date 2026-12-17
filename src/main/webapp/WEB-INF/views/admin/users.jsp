<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="users">

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">Account Directory</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Quản lý người dùng</h1>
</div>

<form method="get" action="${ctx}/admin/users"
      class="ks-card p-4 mb-5 grid gap-3 sm:grid-cols-[1fr_200px_auto] items-end">
    <div>
        <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Tìm kiếm (tên, email, SĐT)</label>
        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" placeholder="Nhập tên, email hoặc số điện thoại..."
               class="ks-input ks-input-sm w-full">
    </div>
    <div>
        <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1">Vai trò</label>
        <select name="role" class="ks-select ks-select-sm w-full">
            <option value="">Tất cả vai trò</option>
            <option value="CUSTOMER" ${role == 'CUSTOMER' ? 'selected' : ''}>Người chơi</option>
            <option value="OWNER" ${role == 'OWNER' ? 'selected' : ''}>Chủ sân</option>
            <option value="ADMIN" ${role == 'ADMIN' ? 'selected' : ''}>Quản trị</option>
        </select>
    </div>
    <div class="flex gap-2">
        <button type="submit" class="ks-btn ks-btn-primary ks-btn-sm"><i data-lucide="search" class="w-4 h-4"></i> Lọc</button>
        <a href="${ctx}/admin/users" class="ks-btn ks-btn-outline ks-btn-sm">Xóa lọc</a>
    </div>
</form>

<div class="ks-card overflow-hidden">
    <div class="ks-table-wrap">
        <table class="ks-table ks-num">
            <thead><tr><th>Họ tên</th><th>Email</th><th>SĐT</th><th>Vai trò</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
            <tbody>
                <c:forEach var="u" items="${lstUser}">
                    <tr>
                        <td class="font-bold"><c:out value="${u.fullName}"/></td>
                        <td><c:out value="${u.email}"/></td>
                        <td><c:out value="${u.phone}"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${u.role == 'ADMIN'}"><span class="ks-pill ks-pill-danger">Quản trị</span></c:when>
                                <c:when test="${u.role == 'OWNER'}"><span class="ks-pill ks-pill-success">Chủ sân</span></c:when>
                                <c:otherwise><span class="ks-pill ks-pill-neutral">Người chơi</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${u.status == 'ACTIVE'}"><span class="ks-pill ks-pill-success">Hoạt động</span></c:when>
                                <c:otherwise><span class="ks-pill ks-pill-danger">Đã khóa</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td>
                            <c:if test="${u.id != sessionScope.currentUser.id}">
                                <c:set var="isLock" value="${u.status == 'ACTIVE'}"/>
                                <button type="button"
                                        class="ks-btn ks-btn-xs ${isLock ? 'ks-btn-danger-outline' : 'ks-btn-primary'}"
                                        onclick="document.getElementById('user-modal-${u.id}').showModal()">
                                    ${isLock ? 'Khóa' : 'Mở khóa'}
                                </button>
                                <dialog id="user-modal-${u.id}" class="ks-modal">
                                    <div class="p-6 space-y-4">
                                        <div class="flex items-center justify-between">
                                            <h3 class="font-display text-2xl font-extrabold uppercase">
                                                ${isLock ? 'Xác nhận khóa tài khoản' : 'Xác nhận mở khóa tài khoản'}
                                            </h3>
                                            <button type="button" onclick="this.closest('dialog').close()" class="p-1 rounded-lg hover:bg-[var(--ks-surface-muted)]">
                                                <i data-lucide="x" class="w-4 h-4"></i>
                                            </button>
                                        </div>
                                        <p class="text-sm text-[var(--ks-text-secondary)]">
                                            Bạn có chắc muốn <b>${isLock ? 'khóa' : 'mở khóa'}</b> tài khoản
                                            <b><c:out value="${u.fullName}"/></b> (<c:out value="${u.email}"/>)?
                                        </p>
                                        <form method="post" action="${ctx}/admin/users" class="flex justify-end gap-2">
                                            <input type="hidden" name="userId" value="${u.id}">
                                            <input type="hidden" name="action" value="${isLock ? 'lock' : 'unlock'}">
                                            <button type="button" class="ks-btn ks-btn-outline" onclick="this.closest('dialog').close()">Hủy</button>
                                            <button type="submit" class="ks-btn ${isLock ? 'ks-btn-danger' : 'ks-btn-primary'}">
                                                ${isLock ? 'Xác nhận khóa' : 'Xác nhận mở khóa'}
                                            </button>
                                        </form>
                                    </div>
                                </dialog>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
    <c:if test="${empty lstUser}">
        <div class="p-10 text-center text-[var(--ks-text-muted)]">Không tìm thấy người dùng nào phù hợp.</div>
    </c:if>
</div>

</t:dashboard-layout>
