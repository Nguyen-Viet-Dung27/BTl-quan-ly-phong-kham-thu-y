<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">📈 Báo cáo & Thống kê</div>
        <div class="page-subtitle">Tổng hợp số liệu hệ thống</div>
    </div>
    <div class="flex gap-8">
        <a href="${pageContext.request.contextPath}/admin/export?type=report&format=excel" class="btn btn-success btn-sm">📥 Xuất Excel</a>
        <a href="${pageContext.request.contextPath}/admin/export?type=report&format=pdf" class="btn btn-danger btn-sm">📄 Xuất PDF</a>
    </div>
</div>

<!-- KPI SUMMARY -->
<div class="stat-grid">
    <div class="stat-card"><div class="stat-icon">📅</div><div class="stat-info"><div class="stat-value">${totalAppointments}</div><div class="stat-label">Tổng lịch hẹn</div></div></div>
    <div class="stat-card"><div class="stat-icon blue">📆</div><div class="stat-info"><div class="stat-value">${appointmentsToday}</div><div class="stat-label">Hôm nay</div></div></div>
    <div class="stat-card"><div class="stat-icon green">📊</div><div class="stat-info"><div class="stat-value">${appointmentsMonth}</div><div class="stat-label">Tháng này</div></div></div>
    <div class="stat-card"><div class="stat-icon orange">💰</div><div class="stat-info"><div class="stat-value"><fmt:formatNumber value="${totalRevenue}" pattern="#,###"/>đ</div><div class="stat-label">Tổng doanh thu</div></div></div>
    <div class="stat-card"><div class="stat-icon red">💵</div><div class="stat-info"><div class="stat-value"><fmt:formatNumber value="${revenueMonth}" pattern="#,###"/>đ</div><div class="stat-label">DT tháng này</div></div></div>
    <div class="stat-card"><div class="stat-icon">🔁</div><div class="stat-info"><div class="stat-value"><fmt:formatNumber value="${returnRate}" pattern="#.0"/>%</div><div class="stat-label">Tỷ lệ quay lại</div></div></div>
    <div class="stat-card"><div class="stat-icon">👥</div><div class="stat-info"><div class="stat-value">${totalCustomers}</div><div class="stat-label">Khách hàng</div></div></div>
    <div class="stat-card"><div class="stat-icon">🐾</div><div class="stat-info"><div class="stat-value">${totalPets}</div><div class="stat-label">Thú cưng</div></div></div>
</div>

<!-- CHARTS -->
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

<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;">
    <div class="card">
        <div class="card-header"><div class="card-title">📊 Phân bổ trạng thái lịch hẹn</div></div>
        <div class="chart-box"><canvas id="statusChart"></canvas></div>
    </div>
    <div class="card">
        <div class="card-header"><div class="card-title">🏆 Bác sĩ nhiều lịch hẹn nhất</div></div>
        <table class="data-table" style="border:none;">
            <thead><tr><th>Hạng</th><th>Bác sĩ</th><th>Số lịch hẹn</th></tr></thead>
            <tbody>
            <c:forEach var="e" items="${topDoctors}" varStatus="s">
            <tr>
                <td><c:choose>
                    <c:when test="${s.index==0}">🥇</c:when>
                    <c:when test="${s.index==1}">🥈</c:when>
                    <c:when test="${s.index==2}">🥉</c:when>
                    <c:otherwise>${s.index+1}</c:otherwise>
                </c:choose></td>
                <td>${e.key}</td>
                <td><strong>${e.value}</strong></td>
            </tr>
            </c:forEach>
            </tbody>
        </table>
    </div>
</div>

</div></div>

<script>
const dl=[<c:forEach var="e" items="${dailyData}" varStatus="s">'${e.key}'<c:if test="${!s.last}">,</c:if></c:forEach>];
const dd=[<c:forEach var="e" items="${dailyData}" varStatus="s">${e.value}<c:if test="${!s.last}">,</c:if></c:forEach>];
new Chart(document.getElementById('dailyChart'),{type:'bar',data:{labels:dl,datasets:[{label:'Lịch hẹn',data:dd,backgroundColor:'rgba(108,99,255,.7)',borderRadius:8,borderSkipped:false}]},options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}},scales:{y:{beginAtZero:true,ticks:{stepSize:1}}}}});

const rl=[<c:forEach var="e" items="${monthlyRevenue}" varStatus="s">'${e.key}'<c:if test="${!s.last}">,</c:if></c:forEach>];
const rd=[<c:forEach var="e" items="${monthlyRevenue}" varStatus="s">${e.value}<c:if test="${!s.last}">,</c:if></c:forEach>];
new Chart(document.getElementById('revenueChart'),{type:'line',data:{labels:rl,datasets:[{label:'Doanh thu',data:rd,borderColor:'#43E97B',backgroundColor:'rgba(67,233,123,.1)',tension:.4,fill:true,pointRadius:5}]},options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{display:false}}}});

const sl=[<c:forEach var="e" items="${appointmentsByStatus}" varStatus="s">'${e.key}'<c:if test="${!s.last}">,</c:if></c:forEach>];
const sd=[<c:forEach var="e" items="${appointmentsByStatus}" varStatus="s">${e.value}<c:if test="${!s.last}">,</c:if></c:forEach>];
new Chart(document.getElementById('statusChart'),{type:'doughnut',data:{labels:sl,datasets:[{data:sd,backgroundColor:['#FFA726','#29B6F6','#66BB6A','#EF5350'],borderWidth:0}]},options:{responsive:true,maintainAspectRatio:false,cutout:'65%'}});
</script>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
