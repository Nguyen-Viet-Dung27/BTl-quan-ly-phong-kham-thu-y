<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">🗓️ Lịch làm việc Bác sĩ</div>
        <div class="page-subtitle">Quản lý ca làm việc và slot khả dụng</div>
    </div>
</div>
<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger">❌ ${error}</div></c:if>

<!-- Doctor selector -->
<div class="card" style="margin-bottom:20px;">
    <form method="get" action="${pageContext.request.contextPath}/admin/schedules" class="flex gap-12 align-items:center">
        <select name="doctorId" class="form-control" style="max-width:300px;" onchange="this.form.submit()">
            <option value="">-- Chọn bác sĩ --</option>
            <c:forEach var="d" items="${doctors}">
                <option value="${d.userId}" ${selectedDoctorId == d.userId ? 'selected' : ''}>${d.fullName}</option>
            </c:forEach>
        </select>
    </form>
</div>

<c:if test="${not empty schedules}">
<div class="card" style="padding:0;overflow:hidden;margin-bottom:20px;">
<div class="table-wrap">
<table class="data-table">
    <thead><tr><th>Thứ</th><th>Giờ bắt đầu</th><th>Giờ kết thúc</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
    <tbody>
    <c:forEach var="s" items="${schedules}">
    <tr>
        <td><strong>${s.dayDisplay}</strong></td>
        <td>${s.startTime}</td>
        <td>${s.endTime}</td>
        <td>
            <c:choose>
                <c:when test="${s.available}"><span class="badge badge-success">✓ Có lịch</span></c:when>
                <c:otherwise><span class="badge badge-danger">✗ Nghỉ</span></c:otherwise>
            </c:choose>
        </td>
        <td>
            <div class="flex gap-8">
                <form method="post" action="${pageContext.request.contextPath}/admin/schedules" style="display:inline;">
                    <input type="hidden" name="action" value="toggle">
                    <input type="hidden" name="id" value="${s.id}">
                    <input type="hidden" name="current" value="${s.available}">
                    <input type="hidden" name="doctorId" value="${selectedDoctorId}">
                    <button type="submit" class="btn btn-secondary btn-sm">🔄 Đổi trạng thái</button>
                </form>
                <form method="post" action="${pageContext.request.contextPath}/admin/schedules" style="display:inline;">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" value="${s.id}">
                    <input type="hidden" name="doctorId" value="${selectedDoctorId}">
                    <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Xóa lịch này?')">🗑️</button>
                </form>
            </div>
        </td>
    </tr>
    </c:forEach>
    </tbody>
</table>
</div>
</div>

<!-- Add schedule form -->
<div class="card">
    <div class="card-title" style="margin-bottom:16px;">➕ Thêm lịch làm việc</div>
    <form method="post" action="${pageContext.request.contextPath}/admin/schedules" class="form-row-3">
        <input type="hidden" name="action" value="create">
        <input type="hidden" name="doctorId" value="${selectedDoctorId}">
        <div class="form-group">
            <label class="form-label">Thứ trong tuần</label>
            <select name="dayOfWeek" class="form-control">
                <option value="MONDAY">Thứ Hai</option>
                <option value="TUESDAY">Thứ Ba</option>
                <option value="WEDNESDAY">Thứ Tư</option>
                <option value="THURSDAY">Thứ Năm</option>
                <option value="FRIDAY">Thứ Sáu</option>
                <option value="SATURDAY">Thứ Bảy</option>
                <option value="SUNDAY">Chủ Nhật</option>
            </select>
        </div>
        <div class="form-group">
            <label class="form-label">Giờ bắt đầu</label>
            <input type="time" name="startTime" class="form-control" value="08:00" required>
        </div>
        <div class="form-group">
            <label class="form-label">Giờ kết thúc</label>
            <input type="time" name="endTime" class="form-control" value="12:00" required>
        </div>
        <div class="form-group" style="align-self:flex-end;">
            <button type="submit" class="btn btn-primary">➕ Thêm</button>
        </div>
    </form>
</div>
</c:if>

<c:if test="${empty selectedDoctorId}">
<div class="empty-state"><span class="empty-icon">🗓️</span><h3>Chọn bác sĩ để xem lịch</h3></div>
</c:if>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
