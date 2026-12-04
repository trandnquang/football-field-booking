<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="t" tagdir="/WEB-INF/tags" %>
<t:dashboard-layout section="admin" active="chat-logs">

<h1 class="text-3xl font-extrabold mb-6">Nhật ký chatbot</h1>

<div class="card bg-base-100 shadow-sm overflow-x-auto mb-10">
    <table class="table">
        <thead><tr><th>Thời gian</th><th>Chế độ</th><th>Câu hỏi</th><th>Câu trả lời</th></tr></thead>
        <tbody>
            <c:forEach var="log" items="${lstChatLog}">
                <tr>
                    <td class="whitespace-nowrap text-sm"><fmt:formatDate value="${log.createdAt}" pattern="dd/MM HH:mm"/></td>
                    <td>
                        <c:choose>
                            <c:when test="${log.mode == 'GEMINI'}"><span class="badge badge-primary">Gemini</span></c:when>
                            <c:otherwise><span class="badge badge-ghost">FAQ</span></c:otherwise>
                        </c:choose>
                    </td>
                    <td class="max-w-xs"><p class="whitespace-pre-line text-sm"><c:out value="${log.question}"/></p></td>
                    <td class="max-w-md"><p class="whitespace-pre-line text-sm"><c:out value="${log.answer}"/></p></td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
    <c:if test="${empty lstChatLog}">
        <div class="p-8 text-center opacity-70">Chưa có lượt chat nào.</div>
    </c:if>
</div>

<h2 class="text-2xl font-bold mb-1">Hộp thư gửi đi (mô phỏng)</h2>
<p class="opacity-70 text-sm mb-4">Project chưa cấu hình SMTP nên "email" được ghi vào đây thay vì gửi thật. Link đặt lại mật khẩu nằm trong nội dung email.</p>
<div class="card bg-base-100 shadow-sm overflow-x-auto">
    <table class="table">
        <thead><tr><th>Thời gian</th><th>Gửi tới</th><th>Tiêu đề</th><th>Nội dung</th></tr></thead>
        <tbody>
            <c:forEach var="mail" items="${lstOutbox}">
                <tr>
                    <td class="whitespace-nowrap text-sm">${mail[3]}</td>
                    <td><c:out value="${mail[0]}"/></td>
                    <td><c:out value="${mail[1]}"/></td>
                    <td class="max-w-md"><p class="whitespace-pre-line text-sm break-all"><c:out value="${mail[2]}"/></p></td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
    <c:if test="${empty lstOutbox}">
        <div class="p-8 text-center opacity-70">Chưa có email nào được tạo.</div>
    </c:if>
</div>

</t:dashboard-layout>
