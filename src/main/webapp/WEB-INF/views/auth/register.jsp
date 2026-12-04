<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-md mx-auto">
    <div class="card bg-base-100 shadow-sm">
        <form method="post" action="${pageContext.request.contextPath}/register" class="card-body gap-4">
            <h1 class="text-2xl font-extrabold text-center">Tạo tài khoản Kèo Sân</h1>
            <p class="text-center text-sm opacity-70 -mt-2">Một tài khoản dùng cho cả đặt sân và đăng sân cho thuê.</p>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Họ tên</span></label>
                <input type="text" name="fullName" value="${fullName}" required class="input input-bordered w-full" placeholder="Nguyễn Văn A">
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Email</span></label>
                <input type="email" name="email" value="${email}" required class="input input-bordered w-full" placeholder="ban@example.com">
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Số điện thoại</span></label>
                <input type="tel" name="phone" value="${phone}" class="input input-bordered w-full" placeholder="09xxxxxxxx">
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Mật khẩu (ít nhất 6 ký tự)</span></label>
                <input type="password" name="password" required minlength="6" class="input input-bordered w-full" placeholder="••••••••">
            </div>
            <button type="submit" class="btn btn-primary btn-lg w-full">Đăng ký</button>
            <p class="text-center text-sm opacity-70">
                Đã có tài khoản?
                <a href="${pageContext.request.contextPath}/login" class="link link-primary font-medium">Đăng nhập</a>
            </p>
        </form>
    </div>
</div>

<jsp:include page="../layout/footer.jsp"/>
