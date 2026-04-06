<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">🏠 Trang chủ khách hàng</div>
        <div class="page-subtitle">Xin chào, <strong>${sessionScope.loggedUser.fullName}</strong> 👋</div>
    </div>
    <a href="${pageContext.request.contextPath}/customer/appointments" class="btn btn-primary">📅 Đặt lịch khám</a>
</div>

<!-- Reminders -->
<c:forEach var="r" items="${reminders}">
<div class="alert alert-warning">
    ⏰ <strong>Nhắc lịch:</strong> ${r.petName} có lịch khám với ${r.doctorName} lúc ${r.timeSlot} — Sắp tới!
</div>
</c:forEach>

<!-- Stats -->
<div class="stat-grid">
    <div class="stat-card"><div class="stat-icon orange">⏳</div><div class="stat-info"><div class="stat-value">${countWaiting}</div><div class="stat-label">Lịch hẹn chờ</div></div></div>
    <div class="stat-card"><div class="stat-icon red">💰</div><div class="stat-info"><div class="stat-value">${countPendingPay}</div><div class="stat-label">Hóa đơn chưa thanh toán</div></div></div>
    <div class="stat-card"><div class="stat-icon green">🐾</div><div class="stat-info"><div class="stat-value">${pets.size()}</div><div class="stat-label">Thú cưng</div></div></div>
    <div class="stat-card"><div class="stat-icon">⭐</div><div class="stat-info"><div class="stat-value">${loyaltyPoints}</div><div class="stat-label">Điểm thưởng</div></div></div>
</div>

<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:20px;">
<!-- Recent appointments -->
<div class="card">
    <div class="card-header">
        <div class="card-title">📅 Lịch hẹn gần đây</div>
        <a href="${pageContext.request.contextPath}/customer/appointments" class="btn btn-outline btn-sm">Xem tất cả</a>
    </div>
    <c:forEach var="a" items="${appointments}">
    <div style="padding:10px 0;border-bottom:1px solid var(--border);display:flex;align-items:center;gap:12px;">
        <span style="font-size:24px;">${a.petSpecies.contains('Chó')||a.petSpecies.contains('Dog')?'🐶':'🐱'}</span>
        <div style="flex:1;">
            <div class="fw-bold">${a.petName} — <span class="text-mute">${a.doctorName}</span></div>
            <div class="text-mute" style="font-size:12px;">${a.timeSlot} · ${a.reason}</div>
        </div>
        <span class="badge badge-${a.statusBadgeClass.replace('badge-','')}">${a.statusDisplay}</span>
    </div>
    </c:forEach>
    <c:if test="${empty appointments}">
    <div class="empty-state"><span class="empty-icon">📅</span><h3>Chưa có lịch hẹn</h3>
    <a href="${pageContext.request.contextPath}/customer/appointments" class="btn btn-primary btn-sm">Đặt lịch ngay</a></div>
    </c:if>
</div>

<!-- AI Suggestions -->
<div class="card">
    <div class="card-header"><div class="card-title">🤖 Gợi ý AI chăm sóc</div></div>
    <c:choose>
    <c:when test="${not empty aiSuggestions}">
        <c:forEach var="s" items="${aiSuggestions}">
        <div class="ai-item">💡 ${s}</div>
        </c:forEach>
    </c:when>
    <c:otherwise>
        <div class="empty-state" style="padding:24px;"><span class="empty-icon">🤖</span><p>Đưa thú cưng đi khám để nhận gợi ý!</p></div>
    </c:otherwise>
    </c:choose>
    <div style="margin-top:16px;padding-top:16px;border-top:1px solid var(--border);">
        <a href="${pageContext.request.contextPath}/customer/appointments" class="btn btn-primary btn-sm">📅 Đặt lịch khám</a>
    </div>
</div>
</div>

<!-- Pets -->
<div class="card" style="margin-bottom:20px;">
    <div class="card-header">
        <div class="card-title">🐾 Thú cưng của tôi</div>
        <a href="${pageContext.request.contextPath}/customer/pets" class="btn btn-outline btn-sm">Quản lý</a>
    </div>
    <div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(180px,1fr));gap:16px;margin-top:8px;">
    <c:forEach var="p" items="${pets}">
    <div style="background:var(--surface2);border-radius:var(--radius);padding:16px;text-align:center;">
        <div style="font-size:40px;">${p.speciesEmoji}</div>
        <div class="fw-bold" style="margin-top:8px;">${p.name}</div>
        <div class="text-mute" style="font-size:12px;">${p.species} · ${p.age} tuổi</div>
    </div>
    </c:forEach>
    <c:if test="${empty pets}">
    <a href="${pageContext.request.contextPath}/customer/pets" style="display:flex;flex-direction:column;align-items:center;justify-content:center;background:var(--surface2);border-radius:var(--radius);padding:24px;text-decoration:none;color:var(--primary);border:2px dashed var(--border);">
        <span style="font-size:32px;">➕</span><span style="margin-top:8px;font-weight:600;">Thêm thú cưng</span>
    </a>
    </c:if>
    </div>
</div>

<!-- Notifications -->
<c:if test="${not empty notifications}">
<div class="card">
    <div class="card-header">
        <div class="card-title">🔔 Thông báo mới</div>
        <a href="${pageContext.request.contextPath}/notifications" class="btn btn-outline btn-sm">Xem tất cả</a>
    </div>
    <c:forEach var="n" items="${notifications}">
    <div style="display:flex;gap:12px;padding:10px 0;border-bottom:1px solid var(--border);">
        <span style="font-size:20px;">${n.typeIcon}</span>
        <div>
            <div class="fw-bold" style="font-size:13.5px;">${n.title}</div>
            <div class="text-mute" style="font-size:12px;">${n.message}</div>
        </div>
    </div>
    </c:forEach>
</div>
</c:if>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
