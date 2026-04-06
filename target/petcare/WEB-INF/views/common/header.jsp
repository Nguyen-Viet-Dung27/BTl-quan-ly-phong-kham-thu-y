<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%
    com.petcare.model.User loggedUser = (com.petcare.model.User) session.getAttribute("loggedUser");
    int unreadCount = 0;
    if (loggedUser != null) {
        try {
            com.petcare.dao.NotificationDAO nd = new com.petcare.dao.NotificationDAO();
            unreadCount = nd.countUnread(loggedUser.getId());
        } catch (Exception e) { /* ignore */ }
    }
    String currentUri = request.getRequestURI();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>PetCare - Phòng Khám Thú Y</title>
    <meta name="description" content="Hệ thống quản lý phòng khám thú y PetCare - Chăm sóc thú cưng tốt nhất">
    <link rel="icon" href="<%=request.getContextPath()%>/css/favicon.ico" type="image/x-icon">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body>

<!-- ═══════════════════ NAVBAR ═══════════════════ -->
<nav class="navbar" id="mainNavbar">
    <a class="navbar-brand" href="<%=request.getContextPath()%>/">
        <div class="brand-icon">🐾</div>
        PetCare
    </a>

    <% if (loggedUser == null) { %>
    <ul class="navbar-nav">
        <li><a href="<%=request.getContextPath()%>/" class="<%=currentUri.endsWith("/") || currentUri.endsWith("index.jsp") ? "active" : ""%>">🏠 Trang chủ</a></li>
        <li><a href="<%=request.getContextPath()%>/about">ℹ️ Giới thiệu</a></li>
        <li><a href="<%=request.getContextPath()%>/doctors-list">👨‍⚕️ Bác sĩ</a></li>
        <li><a href="<%=request.getContextPath()%>/contact">📞 Liên hệ</a></li>
    </ul>
    <div class="navbar-spacer"></div>
    <div class="navbar-right">
        <a href="<%=request.getContextPath()%>/login" class="btn btn-outline btn-sm">Đăng nhập</a>
        <a href="<%=request.getContextPath()%>/register" class="btn btn-primary btn-sm">Đăng ký</a>
    </div>

    <% } else if (loggedUser.getRole() == com.petcare.model.User.Role.ADMIN) { %>
    <ul class="navbar-nav">
        <li><a href="<%=request.getContextPath()%>/admin/dashboard" class="<%=currentUri.contains("dashboard") ? "active" : ""%>">📊 Dashboard</a></li>
        <li><a href="<%=request.getContextPath()%>/admin/doctors" class="<%=currentUri.contains("doctors") ? "active" : ""%>">👨‍⚕️ Bác sĩ</a></li>
        <li><a href="<%=request.getContextPath()%>/admin/appointments" class="<%=currentUri.contains("appointments") ? "active" : ""%>">📅 Lịch hẹn</a></li>
        <li><a href="<%=request.getContextPath()%>/admin/invoices" class="<%=currentUri.contains("invoices") ? "active" : ""%>">💰 Hóa đơn</a></li>
        <li><a href="<%=request.getContextPath()%>/admin/medicines" class="<%=currentUri.contains("medicines") ? "active" : ""%>">💊 Thuốc</a></li>
        <li><a href="<%=request.getContextPath()%>/admin/reports" class="<%=currentUri.contains("reports") ? "active" : ""%>">📈 Báo cáo</a></li>
        <li><a href="<%=request.getContextPath()%>/admin/schedules" class="<%=currentUri.contains("schedules") ? "active" : ""%>">🗓️ Lịch làm</a></li>
        <li><a href="<%=request.getContextPath()%>/admin/users" class="<%=currentUri.contains("users") ? "active" : ""%>">👥 Tài khoản</a></li>
        <li><a href="<%=request.getContextPath()%>/admin/medical-records" class="<%=currentUri.contains("medical-records") ? "active" : ""%>">📋 Bệnh án</a></li>
    </ul>
    <div class="navbar-spacer"></div>
    <div class="navbar-right">
        <a href="<%=request.getContextPath()%>/notifications" class="notif-btn" title="Thông báo">
            🔔<% if (unreadCount > 0) { %><span class="notif-badge"><%=unreadCount%></span><% } %>
        </a>
        <div class="user-menu">
            <button class="user-btn" onclick="toggleDropdown()">
                <div class="user-avatar">
                    <% if (loggedUser.getAvatarUrl() != null) { %>
                        <img src="<%=request.getContextPath()%>/<%=loggedUser.getAvatarUrl()%>" alt="">
                    <% } else { %><%=loggedUser.getAvatarInitials()%><% } %>
                </div>
                <span class="user-name"><%=loggedUser.getFullName()%></span> ▾
            </button>
            <div class="user-dropdown" id="userDropdown">
                <a href="<%=request.getContextPath()%>/profile">👤 Hồ sơ</a>
                <hr class="divider">
                <a href="<%=request.getContextPath()%>/logout" class="logout">🚪 Đăng xuất</a>
            </div>
        </div>
    </div>

    <% } else if (loggedUser.getRole() == com.petcare.model.User.Role.DOCTOR) { %>
    <ul class="navbar-nav">
        <li><a href="<%=request.getContextPath()%>/doctor/dashboard" class="<%=currentUri.contains("dashboard") ? "active" : ""%>">🏠 Dashboard</a></li>
        <li><a href="<%=request.getContextPath()%>/doctor/appointments" class="<%=currentUri.contains("appointments") ? "active" : ""%>">📅 Lịch hẹn</a></li>
        <li><a href="<%=request.getContextPath()%>/doctor/medical-records" class="<%=currentUri.contains("medical") ? "active" : ""%>">📋 Bệnh án</a></li>
        <li><a href="<%=request.getContextPath()%>/doctor/schedule" class="<%=currentUri.contains("schedule") ? "active" : ""%>">🗓️ Lịch làm</a></li>
    </ul>
    <div class="navbar-spacer"></div>
    <div class="navbar-right">
        <a href="<%=request.getContextPath()%>/notifications" class="notif-btn">
            🔔<% if (unreadCount > 0) { %><span class="notif-badge"><%=unreadCount%></span><% } %>
        </a>
        <div class="user-menu">
            <button class="user-btn" onclick="toggleDropdown()">
                <div class="user-avatar"><%=loggedUser.getAvatarInitials()%></div>
                <span class="user-name"><%=loggedUser.getFullName()%></span> ▾
            </button>
            <div class="user-dropdown" id="userDropdown">
                <a href="<%=request.getContextPath()%>/profile">👤 Hồ sơ</a>
                <hr class="divider">
                <a href="<%=request.getContextPath()%>/logout" class="logout">🚪 Đăng xuất</a>
            </div>
        </div>
    </div>

    <% } else { /* CUSTOMER */ %>
    <ul class="navbar-nav">
        <li><a href="<%=request.getContextPath()%>/customer/dashboard" class="<%=currentUri.contains("dashboard") ? "active" : ""%>">🏠 Dashboard</a></li>
        <li><a href="<%=request.getContextPath()%>/customer/appointments" class="<%=currentUri.contains("appointments") ? "active" : ""%>">📅 Đặt lịch</a></li>
        <li><a href="<%=request.getContextPath()%>/customer/pets" class="<%=currentUri.contains("pets") ? "active" : ""%>">🐾 Thú cưng</a></li>
        <li><a href="<%=request.getContextPath()%>/customer/medical-records" class="<%=currentUri.contains("medical-records") ? "active" : ""%>">📋 Bệnh án</a></li>
        <li><a href="<%=request.getContextPath()%>/customer/invoices" class="<%=currentUri.contains("invoices") ? "active" : ""%>">💰 Hóa đơn</a></li>
        <li><a href="<%=request.getContextPath()%>/doctors-list">👨‍⚕️ Bác sĩ</a></li>
    </ul>
    <div class="navbar-spacer"></div>
    <div class="navbar-right">
        <div style="padding:6px 12px;background:var(--primary-light);border-radius:20px;font-size:13px;font-weight:700;color:var(--primary);">
            ⭐ <%=loggedUser.getLoyaltyPoints()%> điểm
        </div>
        <a href="<%=request.getContextPath()%>/notifications" class="notif-btn">
            🔔<% if (unreadCount > 0) { %><span class="notif-badge"><%=unreadCount%></span><% } %>
        </a>
        <div class="user-menu">
            <button class="user-btn" onclick="toggleDropdown()">
                <div class="user-avatar"><%=loggedUser.getAvatarInitials()%></div>
                <span class="user-name"><%=loggedUser.getFullName()%></span> ▾
            </button>
            <div class="user-dropdown" id="userDropdown">
                <a href="<%=request.getContextPath()%>/profile">👤 Hồ sơ</a>
                <a href="<%=request.getContextPath()%>/notifications">🔔 Thông báo</a>
                <hr class="divider">
                <a href="<%=request.getContextPath()%>/logout" class="logout">🚪 Đăng xuất</a>
            </div>
        </div>
    </div>
    <% } %>
</nav>

<!-- Toast container for reminders -->
<div class="toast-container" id="toastContainer"></div>

<script>
function toggleDropdown() {
    document.getElementById('userDropdown').classList.toggle('show');
}
document.addEventListener('click', e => {
    if (!e.target.closest('.user-menu')) {
        const dd = document.getElementById('userDropdown');
        if (dd) dd.classList.remove('show');
    }
});
function showToast(icon, title, message) {
    const c = document.getElementById('toastContainer');
    const t = document.createElement('div');
    t.className = 'toast';
    t.innerHTML = `<div class="toast-icon">${icon}</div><div class="toast-body"><div class="toast-title">${title}</div><div class="toast-message">${message}</div></div><div>✕</div>`;
    c.appendChild(t);
    t.addEventListener('click', () => { t.classList.add('removing'); setTimeout(() => t.remove(), 300); });
    setTimeout(() => { if (t.parentNode) { t.classList.add('removing'); setTimeout(() => t.remove(), 300); } }, 5000);
}
</script>
