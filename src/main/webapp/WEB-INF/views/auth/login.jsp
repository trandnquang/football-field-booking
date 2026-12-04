<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<div class="max-w-md mx-auto">
    <div class="card bg-base-100 shadow-sm">
        <form method="post" action="${pageContext.request.contextPath}/login" class="card-body gap-4">
            <h1 class="text-2xl font-extrabold text-center">Đăng nhập Kèo Sân</h1>
            <c:if test="${param.registered == '1'}">
                <div class="alert alert-success py-2 text-sm">Đăng ký thành công! Đăng nhập để đặt sân nhé.</div>
            </c:if>
            <c:if test="${param.reset == '1'}">
                <div class="alert alert-success py-2 text-sm">Đã đặt lại mật khẩu. Đăng nhập bằng mật khẩu mới nhé.</div>
            </c:if>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Email</span></label>
                <input type="email" name="email" required class="input input-bordered w-full" placeholder="ban@example.com">
            </div>
            <div class="form-control">
                <label class="label"><span class="label-text font-medium">Mật khẩu</span></label>
                <input type="password" name="password" required class="input input-bordered w-full" placeholder="••••••••">
            </div>
            <div class="flex justify-end">
                <a href="${pageContext.request.contextPath}/forgot-password" class="link link-primary text-sm">Quên mật khẩu?</a>
            </div>
            <button type="submit" class="btn btn-primary btn-lg w-full">Đăng nhập</button>
            <p class="text-center text-sm opacity-70">
                Chưa có tài khoản?
                <a href="${pageContext.request.contextPath}/register" class="link link-primary font-medium">Đăng ký ngay</a>
            </p>
            <div class="divider my-0">Tài khoản demo</div>
            <div class="text-xs bg-base-200 rounded-xl p-3 space-y-1 font-mono">
                <div>admin@sanbong.vn / Admin@123</div>
                <div>owner@sanbong.vn / Owner@123</div>
                <div>khach@sanbong.vn / Khach@123</div>
            </div>
        </form>
    </div>
</div>

<jsp:include page="../layout/footer.jsp"/>
