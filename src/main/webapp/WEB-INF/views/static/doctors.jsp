<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div style="max-width:1000px;margin:auto;padding:100px 24px 60px;">
<h1 style="font-size:36px;font-weight:800;margin-bottom:8px;text-align:center;">👨‍⚕️ Đội ngũ Bác sĩ</h1>
<p style="text-align:center;color:var(--text-mute);margin-bottom:48px;">Chuyên gia hàng đầu trong chăm sóc thú cưng</p>
<div class="doctor-grid">
    <c:choose>
        <c:when test="${not empty requestScope.doctors}">
            <c:forEach var="doc" items="${requestScope.doctors}">
                <div class="doctor-card">
                    <div class="doctor-avatar-lg">
                        <c:choose>
                            <c:when test="${not empty doc.avatarUrl}">
                                <img src="${pageContext.request.contextPath}/${doc.avatarUrl}" alt="${doc.fullName}" style="width:100%;height:100%;border-radius:50%;object-fit:cover;">
                            </c:when>
                            <c:otherwise>
                                ${doc.avatarInitials}
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="doctor-name">BS. ${doc.fullName}</div>
                    <div class="doctor-spec">Bác sĩ Thú y</div>
                    <div style="font-size:13px;color:var(--text-mute);margin:8px 0;text-align:center;">Sẵn sàng hỗ trợ và tư vấn nhiệt tình cho thú cưng của bạn. Liên hệ: ${doc.phone}</div>
                    <div class="doctor-fee">Vui lòng liên hệ</div>
                    <span class="badge badge-success">⭐ Sẵn sàng phục vụ</span>
                </div>
            </c:forEach>
        </c:when>
        <c:otherwise>
            <div style="text-align:center; width:100%; padding:20px; color:var(--text-mute);">Chưa có bác sĩ nào trong hệ thống.</div>
        </c:otherwise>
    </c:choose>
</div>
<div style="text-align:center;margin-top:48px;">
    <a href="${pageContext.request.contextPath}/customer/appointments" class="btn btn-primary btn-lg">📅 Đặt lịch với bác sĩ ngay</a>
</div>
</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
