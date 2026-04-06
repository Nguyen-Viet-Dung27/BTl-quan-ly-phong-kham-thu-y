<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">🗓️ Lịch làm việc của tôi</div></div>
    <button class="btn btn-primary" onclick="openModal('createModal')">➕ Thêm ca làm</button>
</div>
<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>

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
        <td><c:choose>
            <c:when test="${s.available}"><span class="badge badge-success">✓ Có lịch</span></c:when>
            <c:otherwise><span class="badge badge-danger">✗ Nghỉ</span></c:otherwise>
        </c:choose></td>
        <td>
            <form method="post" action="${pageContext.request.contextPath}/doctor/schedule" style="display:inline;">
                <input type="hidden" name="action" value="toggle">
                <input type="hidden" name="id" value="${s.id}">
                <input type="hidden" name="current" value="${s.available}">
                <button type="submit" class="btn btn-secondary btn-sm">🔄 Đổi</button>
            </form>
            <form method="post" action="${pageContext.request.contextPath}/doctor/schedule" style="display:inline;">
                <input type="hidden" name="action" value="delete">
                <input type="hidden" name="id" value="${s.id}">
                <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Xóa lịch?')">🗑️</button>
            </form>
        </td>
    </tr>
    </c:forEach>
    <c:if test="${empty schedules}">
    <tr><td colspan="5"><div class="empty-state"><span class="empty-icon">🗓️</span><h3>Chưa có lịch làm việc</h3></div></td></tr>
    </c:if>
    </tbody>
</table>
</div>
</div>

<div class="modal-overlay" id="createModal">
<div class="modal">
    <div class="modal-header"><div class="modal-title">➕ Thêm ca làm</div><button class="modal-close" onclick="closeModal('createModal')">✕</button></div>
    <form method="post" action="${pageContext.request.contextPath}/doctor/schedule">
        <input type="hidden" name="action" value="create">
        <div class="form-group">
            <label class="form-label">Thứ trong tuần</label>
            <select name="dayOfWeek" class="form-control">
                <option value="MONDAY">Thứ Hai</option><option value="TUESDAY">Thứ Ba</option>
                <option value="WEDNESDAY">Thứ Tư</option><option value="THURSDAY">Thứ Năm</option>
                <option value="FRIDAY">Thứ Sáu</option><option value="SATURDAY">Thứ Bảy</option>
                <option value="SUNDAY">Chủ Nhật</option>
            </select>
        </div>
        <div class="form-row">
            <div class="form-group"><label class="form-label">Giờ bắt đầu</label><input type="time" name="startTime" class="form-control" value="08:00" required></div>
            <div class="form-group"><label class="form-label">Giờ kết thúc</label><input type="time" name="endTime" class="form-control" value="12:00" required></div>
        </div>
        <div class="flex gap-12" style="justify-content:flex-end;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('createModal')">Hủy</button>
            <button type="submit" class="btn btn-primary">➕ Thêm</button>
        </div>
    </form>
</div>
</div>
<script>
function openModal(id) { document.getElementById(id).classList.add('show'); }
function closeModal(id) { document.getElementById(id).classList.remove('show'); }
document.querySelectorAll('.modal-overlay').forEach(o=>o.addEventListener('click',e=>{if(e.target===o)o.classList.remove('show');}));
</script>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
