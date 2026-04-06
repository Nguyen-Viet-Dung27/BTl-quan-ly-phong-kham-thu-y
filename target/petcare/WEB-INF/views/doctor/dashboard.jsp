<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">🏠 Dashboard Bác sĩ</div>
        <div class="page-subtitle">Xin chào, <strong>${sessionScope.loggedUser.fullName}</strong></div>
    </div>
    <a href="${pageContext.request.contextPath}/doctor/appointments" class="btn btn-primary">📅 Xem lịch hẹn</a>
</div>

<!-- Stat cards -->
<div class="stat-grid">
    <div class="stat-card"><div class="stat-icon orange">⏳</div><div class="stat-info"><div class="stat-value">${countWaiting}</div><div class="stat-label">Chờ khám</div></div></div>
    <div class="stat-card"><div class="stat-icon blue">🔵</div><div class="stat-info"><div class="stat-value">${countInProgress}</div><div class="stat-label">Đang khám</div></div></div>
    <div class="stat-card"><div class="stat-icon green">✅</div><div class="stat-info"><div class="stat-value">${countCompleted}</div><div class="stat-label">Hoàn thành</div></div></div>
    <div class="stat-card"><div class="stat-icon">🔔</div><div class="stat-info"><div class="stat-value">${unreadCount}</div><div class="stat-label">Thông báo chưa đọc</div></div></div>
</div>

<!-- Reminder alerts -->
<c:if test="${not empty reminders}">
<div style="margin-bottom:24px;">
    <c:forEach var="r" items="${reminders}">
    <div class="alert alert-warning">
        ⏰ <strong>Sắp tới lịch khám!</strong> ${r.petName} - ${r.customerName} lúc ${r.timeSlot}
        <a href="${pageContext.request.contextPath}/doctor/appointments" style="margin-left:8px;color:var(--primary);font-weight:700;">Xem chi tiết →</a>
    </div>
    </c:forEach>
</div>
</c:if>

<style>
.status-dot { width: 8px; height: 8px; border-radius: 50%; }
.status-dot-WAITING { background-color: #FFA726; }
.status-dot-IN_PROGRESS { background-color: #29B6F6; }
.status-dot-COMPLETED { background-color: #66BB6A; }
.status-dot-CANCELLED { background-color: #EF5350; }
.appointment-item { padding: 12px; border-bottom: 1px solid var(--border); display: flex; align-items: center; gap: 12px; }
</style>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;">
<!-- Today's appointments -->
<div class="card">
    <div class="card-header">
        <div class="card-title">📅 Lịch hẹn hôm nay</div>
        <a href="${pageContext.request.contextPath}/doctor/appointments" class="btn btn-outline btn-sm">Xem tất cả</a>
    </div>
    <c:forEach var="a" items="${appointments}">
    <div class="appointment-item">
        <div class="status-dot status-dot-${a.status.name()}"></div>
        <div style="flex:1;">
            <div class="fw-bold">${a.petName} <span class="text-mute">(${a.petSpecies})</span></div>
            <div class="text-mute" style="font-size:12px;">${a.customerName} · ${a.timeSlot} · ${a.reason}</div>
        </div>
        <span class="badge badge-${a.statusBadgeClass.replace('badge-','')}">${a.statusDisplay}</span>
    </div>
    </c:forEach>
    <c:if test="${empty appointments}">
    <div class="empty-state"><span class="empty-icon">🎉</span><h3>Không có lịch hẹn</h3></div>
    </c:if>
</div>

<!-- Recent medical records -->
<div class="card">
    <div class="card-header">
        <div class="card-title">📋 Bệnh án gần đây</div>
        <a href="${pageContext.request.contextPath}/doctor/medical-records" class="btn btn-outline btn-sm">Xem tất cả</a>
    </div>
    <c:forEach var="r" items="${recentRecords}">
    <div style="padding:12px;border-bottom:1px solid var(--border);">
        <div class="fw-bold">${r.petName} — <span style="color:var(--primary);">${r.diagnosis}</span></div>
        <div class="text-mute" style="font-size:12px;">${r.customerName} · ${r.createdAt}</div>
    </div>
    </c:forEach>
    <c:if test="${empty recentRecords}">
    <div class="empty-state"><span class="empty-icon">📋</span><h3>Chưa có bệnh án</h3></div>
    </c:if>
</div>
</div>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
