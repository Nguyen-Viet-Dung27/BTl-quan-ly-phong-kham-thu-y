<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">📅 Quản lý Lịch hẹn</div>
        <div class="page-subtitle">Tổng cộng ${pagination.totalRecords} lịch hẹn</div>
    </div>
</div>

<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger">❌ ${error}</div></c:if>

<div class="card" style="padding:0;overflow:hidden;">
<div class="table-wrap">
<table class="data-table">
    <thead><tr>
        <th>ID</th><th>Thú cưng</th><th>Khách hàng</th><th>Bác sĩ</th><th>Ngày giờ</th><th>Trạng thái</th>
    </tr></thead>
    <tbody>
    <c:forEach var="a" items="${appointments}">
    <tr>
        <td>#${a.id}</td>
        <td><strong>${a.petName}</strong><br><small class="text-mute">${a.petSpecies}</small></td>
        <td>${a.customerName}<br><small class="text-mute">${a.customerPhone}</small></td>
        <td>${a.doctorName}</td>
        <td>
            <strong><fmt:formatDate value="<%=new java.util.Date()%>" pattern="dd/MM"/></strong>
            <br><small class="text-mute">${a.timeSlot}</small>
        </td>
        <td><span class="badge badge-${a.statusBadgeClass.replace('badge-','')}">${a.statusDisplay}</span></td>

    </tr>
    </c:forEach>
    <c:if test="${empty appointments}">
    <tr><td colspan="7"><div class="empty-state"><span class="empty-icon">📅</span><h3>Không có lịch hẹn nào</h3></div></td></tr>
    </c:if>
    </tbody>
</table>
</div>
<c:if test="${pagination.totalPages > 1}">
<div class="pagination" style="padding:16px;">
    <c:if test="${pagination.hasPrevious}"><a class="page-btn" href="?page=${pagination.previousPage}">←</a></c:if>
    <c:forEach begin="1" end="${pagination.totalPages}" var="i">
        <a class="page-btn ${i == pagination.currentPage ? 'active' : ''}" href="?page=${i}">${i}</a>
    </c:forEach>
    <c:if test="${pagination.hasNext}"><a class="page-btn" href="?page=${pagination.nextPage}">→</a></c:if>
</div>
</c:if>
</div>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
