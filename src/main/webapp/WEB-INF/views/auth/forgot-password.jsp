<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-md mx-auto">
    <div class="card bg-base-100 shadow-sm">
        <form method="post" action="${pageContext.request.contextPath}/forgot-password" class="card-body gap-4">
            <h1 class="text-2xl font-extrabold text-center">Quên mật khẩu</h1>
            <p class="text-center text-sm opacity-70 -mt-2">
                Nhập email đã đăng ký, Kèo Sân sẽ gửi link đặt lại mật khẩu (hiệu lực 30 phút).
            </p>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Email</span></label>
                <input type="email" name="email" required class="input input-bordered w-full" placeholder="ban@example.com">
            </div>
            <button type="submit" class="btn btn-primary btn-lg w-full">Gửi link đặt lại mật khẩu</button>
            <a href="${pageContext.request.contextPath}/login" class="link link-hover text-sm text-center">Quay lại đăng nhập</a>
        </form>
    </div>
</div>

<jsp:include page="../layout/footer.jsp"/>
