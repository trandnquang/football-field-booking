<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-md mx-auto">
    <div class="card bg-base-100 shadow-sm">
        <form method="post" action="${pageContext.request.contextPath}/reset-password" class="card-body gap-4">
            <h1 class="text-2xl font-extrabold text-center">Đặt lại mật khẩu</h1>
            <input type="hidden" name="token" value="${token}">
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Mật khẩu mới (ít nhất 6 ký tự)</span></label>
                <input type="password" name="newPassword" required minlength="6" class="input input-bordered w-full" placeholder="••••••••">
            </div>
            <button type="submit" class="btn btn-primary btn-lg w-full">Đặt lại mật khẩu</button>
            <a href="${pageContext.request.contextPath}/login" class="link link-hover text-sm text-center">Quay lại đăng nhập</a>
        </form>
    </div>
</div>

<jsp:include page="../layout/footer.jsp"/>
