<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">📅 Lịch hẹn của tôi</div>
        <div class="page-subtitle">Quản lý và xử lý lịch khám</div>
    </div>
</div>
<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger">❌ ${error}</div></c:if>

<div class="card" style="padding:0;overflow:hidden;">
<div class="table-wrap">
<table class="data-table">
    <thead><tr>
        <th>ID</th><th>Thú cưng</th><th>Khách hàng</th><th>Ngày giờ</th><th>Lý do</th><th>Trạng thái</th><th>Thao tác</th>
    </tr></thead>
    <tbody>
    <c:forEach var="a" items="${appointments}">
    <tr>
        <td>#${a.id}</td>
        <td><strong>${a.petName}</strong><br><small class="text-mute">${a.petSpecies}</small></td>
        <td>${a.customerName}<br><small class="text-mute">${a.customerPhone}</small></td>
        <td><strong>${a.timeSlot}</strong></td>
        <td style="max-width:180px;" class="text-truncate">${a.reason}</td>
        <td><span class="badge badge-${a.statusBadgeClass.replace('badge-','')}">${a.statusDisplay}</span></td>
        <td>
            <div class="flex gap-8" style="flex-wrap:wrap;">
            <c:if test="${a.status.name() == 'WAITING'}">
                <form method="post" action="${pageContext.request.contextPath}/doctor/appointments" style="display:inline;">
                    <input type="hidden" name="action" value="accept">
                    <input type="hidden" name="appointmentId" value="${a.id}">
                    <button type="submit" class="btn btn-primary btn-sm">✅ Nhận lịch</button>
                </form>
                <form method="post" action="${pageContext.request.contextPath}/doctor/appointments" style="display:inline;">
                    <input type="hidden" name="action" value="cancel">
                    <input type="hidden" name="appointmentId" value="${a.id}">
                    <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Hủy lịch này?')">❌ Hủy</button>
                </form>
            </c:if>
            <c:if test="${a.status.name() == 'IN_PROGRESS'}">
                <a href="${pageContext.request.contextPath}/doctor/medical-records?action=new&appointmentId=${a.id}" class="btn btn-warning btn-sm">📋 Ghi bệnh án</a>
                <form method="post" action="${pageContext.request.contextPath}/doctor/appointments" style="display:inline;">
                    <input type="hidden" name="action" value="complete">
                    <input type="hidden" name="appointmentId" value="${a.id}">
                    <button type="submit" class="btn btn-success btn-sm" onclick="return confirm('Hoàn thành và tạo hóa đơn?')">🏁 Hoàn thành</button>
                </form>
            </c:if>
            <c:if test="${a.status.name() == 'COMPLETED'}">
                <a href="${pageContext.request.contextPath}/doctor/medical-records?action=view&appointmentId=${a.id}" class="btn btn-secondary btn-sm">📋 Xem bệnh án</a>
            </c:if>
            </div>
        </td>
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
