<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="chat-logs">

<div class="mb-6">
    <div class="text-xs font-bold uppercase tracking-widest text-[#16A34A]">AI &amp; Outbox Telemetry</div>
    <h1 class="font-display text-3xl sm:text-4xl font-extrabold uppercase tracking-tight">Nhật ký chatbot</h1>
</div>

<div class="ks-card overflow-hidden mb-10">
    <div class="ks-table-wrap">
        <table class="ks-table ks-num">
            <thead><tr><th>Thời gian</th><th>Chế độ</th><th>Câu hỏi</th><th>Câu trả lời</th></tr></thead>
            <tbody>
                <c:forEach var="log" items="${lstChatLog}">
                    <tr>
                        <td class="whitespace-nowrap text-xs"><fmt:formatDate value="${log.createdAt}" pattern="dd/MM HH:mm"/></td>
                        <td>
                            <c:choose>
                                <c:when test="${log.mode == 'GEMINI'}"><span class="ks-pill ks-pill-success">Gemini</span></c:when>
                                <c:otherwise><span class="ks-pill ks-pill-neutral">FAQ</span></c:otherwise>
                            </c:choose>
                        </td>
                        <td class="max-w-xs"><p class="whitespace-pre-line text-sm"><c:out value="${log.question}"/></p></td>
                        <td class="max-w-md"><p class="whitespace-pre-line text-sm"><c:out value="${log.answer}"/></p></td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
    <c:if test="${empty lstChatLog}">
        <div class="p-8 text-center text-[var(--ks-text-muted)]">Chưa có lượt chat nào.</div>
    </c:if>
</div>

<div class="mb-4">
    <h2 class="font-display text-2xl font-extrabold uppercase tracking-tight">Hộp thư gửi đi (mô phỏng)</h2>
    <p class="text-sm text-[var(--ks-text-muted)]">Project chưa cấu hình SMTP nên "email" được ghi vào đây thay vì gửi thật. Link đặt lại mật khẩu nằm trong nội dung email.</p>
</div>

<div class="ks-card overflow-hidden">
    <div class="ks-table-wrap">
        <table class="ks-table ks-num">
            <thead><tr><th>Thời gian</th><th>Gửi tới</th><th>Tiêu đề</th><th>Nội dung</th></tr></thead>
            <tbody>
                <c:forEach var="mail" items="${lstOutbox}">
                    <tr>
                        <td class="whitespace-nowrap text-xs">${mail[3]}</td>
                        <td class="font-semibold"><c:out value="${mail[0]}"/></td>
                        <td><c:out value="${mail[1]}"/></td>
                        <td class="max-w-md"><p class="whitespace-pre-line text-xs break-all"><c:out value="${mail[2]}"/></p></td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
    <c:if test="${empty lstOutbox}">
        <div class="p-8 text-center text-[var(--ks-text-muted)]">Chưa có email nào được tạo.</div>
    </c:if>
</div>

</t:dashboard-layout>
