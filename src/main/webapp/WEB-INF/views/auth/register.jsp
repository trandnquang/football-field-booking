<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="../layout/header.jsp"/>

<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="max-w-md mx-auto py-4">
    <div class="ks-card overflow-hidden">
        <div class="px-6 py-5 bg-[#0B1220] text-white text-center relative overflow-hidden">
            <div class="absolute inset-0 ks-tactical-grid pointer-events-none"></div>
            <div class="relative z-10 space-y-1">
                <div class="text-[11px] font-bold uppercase tracking-widest text-[#22C55E]">Join The Pitch</div>
                <h1 class="font-display text-3xl font-extrabold uppercase tracking-tight">Tạo tài khoản Kèo Sân</h1>
                <p class="text-xs text-slate-300">Một tài khoản dùng cho cả đặt sân và đăng sân cho thuê.</p>
            </div>
        </div>

        <form method="post" action="${ctx}/register" class="p-6 space-y-4">
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Họ tên</label>
                <input type="text" name="fullName" value="<c:out value='${fullName}'/>" required class="ks-input w-full" placeholder="Nguyễn Văn A">
            </div>
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Email</label>
                <input type="email" name="email" value="<c:out value='${email}'/>" required class="ks-input w-full" placeholder="ban@example.com">
            </div>
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Số điện thoại</label>
                <input type="tel" name="phone" value="<c:out value='${phone}'/>" class="ks-input w-full ks-num" placeholder="09xxxxxxxx">
            </div>
            <div>
                <label class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Mật khẩu (ít nhất 6 ký tự)</label>
                <input type="password" name="password" required minlength="6" class="ks-input w-full" placeholder="••••••••">
            </div>
            <button type="submit" class="ks-btn ks-btn-peak ks-btn-lg w-full justify-center font-display uppercase tracking-wider text-base">
                Đăng ký tài khoản
            </button>
            <p class="text-center text-sm text-[var(--ks-text-muted)]">
                Đã có tài khoản?
                <a href="${ctx}/login" class="text-[#16A34A] font-bold hover:underline">Đăng nhập</a>
            </p>
        </form>
    </div>
</div>

<jsp:include page="../layout/footer.jsp"/>
