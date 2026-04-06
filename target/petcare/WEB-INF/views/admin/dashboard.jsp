<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout">
<div class="main-content" style="padding-top:28px;">

<div class="page-header">
    <div>
        <div class="page-title">📊 Tổng quan hệ thống</div>
        <div class="page-subtitle">Chào mừng, <strong>${sessionScope.loggedUser.fullName}</strong> | <fmt:formatDate value="<%=new java.util.Date()%>" pattern="dd/MM/yyyy"/></div>
    </div>
    <div class="flex gap-8">
        <a href="${pageContext.request.contextPath}/admin/export?type=report&format=excel" class="btn btn-secondary btn-sm">📥 Excel</a>
        <a href="${pageContext.request.contextPath}/admin/export?type=report&format=pdf" class="btn btn-secondary btn-sm">📄 PDF</a>
    </div>
</div>

<%-- Alerts --%>
<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger">❌ ${error}</div></c:if>

<!-- STAT CARDS -->
<div class="stat-grid">
    <div class="stat-card">
        <div class="stat-icon">📅</div>
        <div class="stat-info">
            <div class="stat-value">${appointmentsToday}</div>
            <div class="stat-label">Lịch hẹn hôm nay</div>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-icon">📆</div>
        <div class="stat-info">
            <div class="stat-value">${appointmentsMonth}</div>
            <div class="stat-label">Lịch hẹn tháng này</div>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-icon blue">👥</div>
        <div class="stat-info">
            <div class="stat-value">${totalCustomers}</div>
            <div class="stat-label">Khách hàng</div>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-icon green">👨‍⚕️</div>
        <div class="stat-info">
            <div class="stat-value">${totalDoctors}</div>
            <div class="stat-label">Bác sĩ</div>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-icon orange">🐾</div>
        <div class="stat-info">
            <div class="stat-value">${totalPets}</div>
            <div class="stat-label">Thú cưng</div>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-icon red">💰</div>
        <div class="stat-info">
            <div class="stat-value"><fmt:formatNumber value="${revenueToday}" pattern="#,###"/>đ</div>
            <div class="stat-label">Doanh thu hôm nay</div>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-icon">💵</div>
        <div class="stat-info">
            <div class="stat-value"><fmt:formatNumber value="${revenueMonth}" pattern="#,###"/>đ</div>
            <div class="stat-label">Doanh thu tháng</div>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-icon">🔁</div>
        <div class="stat-info">
            <div class="stat-value"><fmt:formatNumber value="${returnRate}" pattern="#.0"/>%</div>
            <div class="stat-label">Tỷ lệ quay lại</div>
        </div>
    </div>
</div>

<!-- CHARTS ROW -->
<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:24px;">
    <div class="card">
        <div class="card-header"><div class="card-title">📅 Lịch hẹn 7 ngày gần đây</div></div>
        <div class="chart-box"><canvas id="dailyChart"></canvas></div>
    </div>
    <div class="card">
        <div class="card-header"><div class="card-title">💰 Doanh thu 6 tháng</div></div>
        <div class="chart-box"><canvas id="revenueChart"></canvas></div>
    </div>
</div>

<!-- STATUS PIE + TOP DOCTORS -->
<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:24px;">
    <div class="card">
        <div class="card-header"><div class="card-title">📊 Trạng thái lịch hẹn</div></div>
        <div class="chart-box"><canvas id="statusChart"></canvas></div>
    </div>
    <div class="card">
        <div class="card-header">
            <div class="card-title">🏆 Top bác sĩ</div>
            <a href="${pageContext.request.contextPath}/admin/doctors" class="btn btn-outline btn-sm">Xem tất cả</a>
        </div>
        <table class="data-table" style="border:none;">
            <thead><tr><th>#</th><th>Bác sĩ</th><th>Lịch hẹn</th></tr></thead>
            <tbody>
            <c:forEach var="e" items="${topDoctors}" varStatus="s">
                <tr>
                    <td><span class="badge badge-primary">${s.index+1}</span></td>
                    <td><strong>${e.key}</strong></td>
                    <td><span class="badge badge-info">${e.value}</span></td>
                </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<!-- QUICK ACTIONS -->
<div class="card">
    <div class="card-title" style="margin-bottom:16px;">⚡ Truy cập nhanh</div>
    <div class="flex gap-12" style="flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/admin/doctors?action=create" class="btn btn-primary">➕ Thêm bác sĩ</a>
        <a href="${pageContext.request.contextPath}/admin/appointments" class="btn btn-outline">📅 Quản lý lịch hẹn</a>
        <a href="${pageContext.request.contextPath}/admin/invoices" class="btn btn-outline">💰 Hóa đơn chờ thanh toán</a>
        <a href="${pageContext.request.contextPath}/admin/medicines" class="btn btn-outline">💊 Kho thuốc</a>
        <a href="${pageContext.request.contextPath}/admin/reports" class="btn btn-outline">📈 Báo cáo chi tiết</a>
    </div>
</div>

</div><!-- /main-content -->
</div><!-- /layout -->

<script>
// Daily chart
const dailyLabels = [<c:forEach var="e" items="${dailyData}" varStatus="s">'${e.key}'<c:if test="${!s.last}">,</c:if></c:forEach>];
const dailyData   = [<c:forEach var="e" items="${dailyData}" varStatus="s">${e.value}<c:if test="${!s.last}">,</c:if></c:forEach>];
new Chart(document.getElementById('dailyChart'), {
    type: 'bar',
    data: { labels: dailyLabels, datasets: [{ label: 'Lịch hẹn', data: dailyData,
        backgroundColor: 'rgba(108,99,255,.7)', borderRadius: 8, borderSkipped: false }] },
    options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { y: { beginAtZero: true, ticks: { stepSize: 1 } } } }
});

// Revenue chart
const revLabels = [<c:forEach var="e" items="${monthlyRevenue}" varStatus="s">'${e.key}'<c:if test="${!s.last}">,</c:if></c:forEach>];
const revData   = [<c:forEach var="e" items="${monthlyRevenue}" varStatus="s">${e.value}<c:if test="${!s.last}">,</c:if></c:forEach>];
new Chart(document.getElementById('revenueChart'), {
    type: 'line',
    data: { labels: revLabels, datasets: [{ label: 'Doanh thu (VND)', data: revData,
        borderColor: '#43E97B', backgroundColor: 'rgba(67,233,123,.1)', tension: .4, fill: true, pointRadius: 5 }] },
    options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } } }
});

// Status pie
const statusLabels = [<c:forEach var="e" items="${appointmentsByStatus}" varStatus="s">'${e.key}'<c:if test="${!s.last}">,</c:if></c:forEach>];
const statusData   = [<c:forEach var="e" items="${appointmentsByStatus}" varStatus="s">${e.value}<c:if test="${!s.last}">,</c:if></c:forEach>];
new Chart(document.getElementById('statusChart'), {
    type: 'doughnut',
    data: { labels: statusLabels, datasets: [{ data: statusData,
        backgroundColor: ['#FFA726','#29B6F6','#66BB6A','#EF5350'], borderWidth: 0 }] },
    options: { responsive: true, maintainAspectRatio: false, cutout: '65%' }
});
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
