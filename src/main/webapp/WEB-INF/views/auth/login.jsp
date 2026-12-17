<%@ page contentType="text/html;charset=UTF-8" language="java" %>
    <%@ taglib prefix="c" uri="jakarta.tags.core" %>
        <jsp:include page="../layout/header.jsp" />

        <c:set var="ctx" value="${pageContext.request.contextPath}" />

        <div class="max-w-md mx-auto py-4">
            <div class="ks-card overflow-hidden">
                <div class="px-6 py-5 bg-[#0B1220] text-white text-center relative overflow-hidden">
                    <div class="absolute inset-0 ks-tactical-grid pointer-events-none"></div>
                    <div class="relative z-10 space-y-1">
                        <div class="text-[11px] font-bold uppercase tracking-widest text-[#22C55E]">Matchday Access
                        </div>
                        <h1 class="font-display text-3xl font-extrabold uppercase tracking-tight">Đăng nhập Kèo Sân</h1>
                    </div>
                </div>

                <form method="post" action="${ctx}/login" class="p-6 space-y-4">
                    <c:if test="${param.registered == '1'}">
                        <div
                            class="rounded-xl p-3 bg-emerald-500/15 border border-emerald-500/35 text-emerald-700 dark:text-emerald-300 text-sm font-medium">
                            Đăng ký thành công! Đăng nhập để đặt sân nhé.
                        </div>
                    </c:if>
                    <c:if test="${param.reset == '1'}">
                        <div
                            class="rounded-xl p-3 bg-emerald-500/15 border border-emerald-500/35 text-emerald-700 dark:text-emerald-300 text-sm font-medium">
                            Đã đặt lại mật khẩu. Đăng nhập bằng mật khẩu mới nhé.
                        </div>
                    </c:if>

                    <div>
                        <label
                            class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Email</label>
                        <input type="email" name="email" required class="ks-input w-full" placeholder="ban@example.com">
                    </div>

                    <div>
                        <label
                            class="block text-xs font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-1.5">Mật
                            khẩu</label>
                        <input type="password" name="password" required class="ks-input w-full" placeholder="••••••••">
                    </div>

                    <div class="flex justify-end">
                        <a href="${ctx}/forgot-password"
                            class="text-xs font-semibold text-[#16A34A] hover:underline">Quên mật khẩu?</a>
                    </div>

                    <button type="submit"
                        class="ks-btn ks-btn-primary ks-btn-lg w-full justify-center font-display uppercase tracking-wider text-base">
                        Đăng nhập
                    </button>

                    <p class="text-center text-sm text-[var(--ks-text-muted)]">
                        Chưa có tài khoản?
                        <a href="${ctx}/register" class="text-[#16A34A] font-bold hover:underline">Đăng ký ngay</a>
                    </p>

                    <div class="pt-3 border-t border-[var(--ks-border)]">
                        <div
                            class="text-[11px] font-bold uppercase tracking-wider text-[var(--ks-text-muted)] mb-2 text-center">
                            Tài khoản demo nhanh</div>
                        <div
                            class="text-xs bg-[var(--ks-surface-alt)] border border-[var(--ks-border)] rounded-xl p-3 space-y-1 font-mono">
                            <div>Admin : admin@sanbong.vn / Admin@123</div>
                            <div>Chủ sân 1 : owner@sanbong.vn / Owner@123</div>
                            <div>Chủ sân 2 : chusan.mn@sanbong.vn / Owner@123</div>
                            <div>Chủ sân 3 : chusan.mt@sanbong.vn / Owner@123</div>
                            <div>Chủ sân 4 : chusan.mb@sanbong.vn / Owner@123</div>
                            <div>Người chơi: khach@sanbong.vn / Khach@123</div>
                            <div>Đội trưởng: doitruong@sanbong.vn / Khach@123</div>
                        </div>
                    </div>
                </form>
            </div>
        </div>

        <jsp:include page="../layout/footer.jsp" />