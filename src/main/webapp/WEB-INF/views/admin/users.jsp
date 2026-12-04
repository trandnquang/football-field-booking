<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="users">

<h1 class="text-3xl font-extrabold mb-6">Quản lý người dùng</h1>

<%-- Tìm kiếm & lọc theo vai trò --%>
<form method="get" action="${pageContext.request.contextPath}/admin/users"
      class="card bg-base-100 border border-base-300 shadow-sm p-4 mb-5 grid gap-3 sm:grid-cols-[1fr_200px_auto] items-end">
    <div class="form-control">
        <label class="label py-1"><span class="label-text text-xs font-medium">Tìm kiếm (tên, email, SĐT)</span></label>
        <input type="text" name="keyword" value="<c:out value='${keyword}'/>" placeholder="Nhập tên, email hoặc số điện thoại..."
               class="input input-bordered input-sm w-full">
    </div>
    <div class="form-control">
        <label class="label py-1"><span class="label-text text-xs font-medium">Vai trò</span></label>
        <select name="role" class="select select-bordered select-sm w-full">
            <option value="">Tất cả vai trò</option>
            <option value="CUSTOMER" ${role == 'CUSTOMER' ? 'selected' : ''}>Người chơi</option>
            <option value="OWNER" ${role == 'OWNER' ? 'selected' : ''}>Chủ sân</option>
            <option value="ADMIN" ${role == 'ADMIN' ? 'selected' : ''}>Quản trị</option>
        </select>
    </div>
    <div class="flex gap-2">
        <button type="submit" class="btn btn-primary btn-sm"><i data-lucide="search" class="w-4 h-4"></i> Lọc</button>
        <a href="${pageContext.request.contextPath}/admin/users" class="btn btn-ghost btn-sm">Xóa lọc</a>
    </div>
</form>

<div class="card bg-base-100 border border-base-300 shadow-sm overflow-x-auto">
    <table class="table">
        <thead><tr><th>Họ tên</th><th>Email</th><th>SĐT</th><th>Vai trò</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
        <tbody>
            <c:forEach var="u" items="${lstUser}">
                <tr>
                    <td class="font-medium"><c:out value="${u.fullName}"/></td>
                    <td><c:out value="${u.email}"/></td>
                    <td><c:out value="${u.phone}"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${u.role == 'ADMIN'}"><span class="badge badge-error">Quản trị</span></c:when>
                            <c:when test="${u.role == 'OWNER'}"><span class="badge badge-primary">Chủ sân</span></c:when>
                            <c:otherwise><span class="badge badge-ghost">Người chơi</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${u.status == 'ACTIVE'}"><span class="badge badge-success">Hoạt động</span></c:when>
                            <c:otherwise><span class="badge badge-error">Đã khóa</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:if test="${u.id != sessionScope.currentUser.id}">
                            <c:set var="isLock" value="${u.status == 'ACTIVE'}"/>
                            <button type="button"
                                    class="btn btn-sm btn-outline ${isLock ? 'btn-error' : 'btn-success'}"
                                    onclick="document.getElementById('user-modal-${u.id}').showModal()">
                                ${isLock ? 'Khóa' : 'Mở khóa'}
                            </button>
                            <dialog id="user-modal-${u.id}" class="modal">
                                <div class="modal-box">
                                    <h3 class="font-bold text-lg mb-2">
                                        ${isLock ? 'Xác nhận khóa tài khoản' : 'Xác nhận mở khóa tài khoản'}
                                    </h3>
                                    <p class="text-sm opacity-80 mb-4">
                                        Bạn có chắc muốn <b>${isLock ? 'khóa' : 'mở khóa'}</b> tài khoản
                                        <b><c:out value="${u.fullName}"/></b> (<c:out value="${u.email}"/>)?
                                    </p>
                                    <form method="post" action="${pageContext.request.contextPath}/admin/users" class="modal-action">
                                        <input type="hidden" name="userId" value="${u.id}">
                                        <input type="hidden" name="action" value="${isLock ? 'lock' : 'unlock'}">
                                        <button type="button" class="btn btn-ghost" onclick="this.closest('dialog').close()">Hủy</button>
                                        <button type="submit" class="btn ${isLock ? 'btn-error' : 'btn-primary'}">
                                            ${isLock ? 'Xác nhận khóa' : 'Xác nhận mở khóa'}
                                        </button>
                                    </form>
                                </div>
                                <form method="dialog" class="modal-backdrop"><button>Đóng</button></form>
                            </dialog>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
    <c:if test="${empty lstUser}">
        <div class="p-8 text-center opacity-70">Không tìm thấy người dùng nào phù hợp.</div>
    </c:if>
</div>

</t:dashboard-layout>
