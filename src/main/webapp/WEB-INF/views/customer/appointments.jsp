<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">📅 Đặt lịch khám</div></div>
    <button class="btn btn-primary" onclick="openModal('bookModal')">➕ Đặt lịch mới</button>
</div>
<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger">❌ ${error}</div></c:if>

<div class="card" style="padding:0;overflow:hidden;">
<div class="table-wrap">
<table class="data-table">
    <thead><tr>
        <th>ID</th><th>Thú cưng</th><th>Bác sĩ</th><th>Ngày giờ</th><th>Lý do</th><th>Trạng thái</th><th>Thao tác</th>
    </tr></thead>
    <tbody>
    <c:forEach var="a" items="${appointments}">
    <tr>
        <td>#${a.id}</td>
        <td>${a.petName}</td>
        <td>${a.doctorName}</td>
        <td>${a.timeSlot}</td>
        <td style="max-width:160px;" class="text-truncate">${a.reason}</td>
        <td><span class="badge badge-${a.statusBadgeClass.replace('badge-','')}">${a.statusDisplay}</span></td>
        <td>
            <c:if test="${a.status.name() == 'WAITING'}">
                <form method="post" action="${pageContext.request.contextPath}/customer/appointments" style="display:inline;">
                    <input type="hidden" name="action" value="cancel">
                    <input type="hidden" name="id" value="${a.id}">
                    <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Hủy lịch này?')">❌ Hủy</button>
                </form>
            </c:if>
        </td>
    </tr>
    </c:forEach>
    <c:if test="${empty appointments}">
    <tr><td colspan="7"><div class="empty-state"><span class="empty-icon">📅</span><h3>Chưa có lịch hẹn</h3><button class="btn btn-primary" onclick="openModal('bookModal')">Đặt lịch ngay</button></div></td></tr>
    </c:if>
    </tbody>
</table>
</div>
</div>

<!-- BOOK APPOINTMENT MODAL -->
<div class="modal-overlay" id="bookModal">
<div class="modal modal-lg">
    <div class="modal-header">
        <div class="modal-title">📅 Đặt lịch khám mới</div>
        <button class="modal-close" onclick="closeModal('bookModal')">✕</button>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/customer/appointments" id="bookForm">
        <input type="hidden" name="action" value="book">
        <div class="form-group">
            <label class="form-label">Thú cưng *</label>
            <select name="petId" class="form-control" required>
                <option value="">-- Chọn thú cưng --</option>
                <c:forEach var="p" items="${pets}">
                    <option value="${p.id}">${p.speciesEmoji} ${p.name} (${p.species})</option>
                </c:forEach>
            </select>
            <c:if test="${empty pets}">
            <div class="form-hint">⚠️ Bạn chưa có thú cưng. <a href="${pageContext.request.contextPath}/customer/pets">Thêm thú cưng →</a></div>
            </c:if>
        </div>
        <div class="form-group">
            <label class="form-label">Bác sĩ *</label>
            <select name="doctorId" class="form-control" required>
                <option value="">-- Chọn bác sĩ --</option>
                <c:forEach var="d" items="${doctors}">
                    <option value="${d.userId}">${d.fullName} — ${d.specialization} (<fmt:formatNumber value="${d.consultationFee}" pattern="#,###"/>đ)</option>
                </c:forEach>
            </select>
        </div>
        <div class="form-group">
            <label class="form-label">Ngày & giờ khám *</label>
            <input type="datetime-local" id="appointmentDate" name="appointmentDate" class="form-control" required>
            <div class="form-error" id="dateError"></div>
            <div class="form-hint">⚠️ Chỉ chọn ngày giờ trong tương lai (ít nhất 30 phút từ bây giờ)</div>
        </div>
        <div class="form-group">
            <label class="form-label">Lý do khám</label>
            <textarea name="reason" class="form-control" placeholder="Mô tả triệu chứng hoặc lý do khám..." rows="3"></textarea>
        </div>
        <div class="flex gap-12" style="justify-content:flex-end;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('bookModal')">Hủy</button>
            <button type="submit" class="btn btn-primary" id="bookBtn">📅 Đặt lịch</button>
        </div>
    </form>
</div>
</div>

<script>
function openModal(id) { document.getElementById(id).classList.add('show'); setMinDatetime('appointmentDate'); }
function closeModal(id) { document.getElementById(id).classList.remove('show'); }
document.querySelectorAll('.modal-overlay').forEach(o=>o.addEventListener('click',e=>{if(e.target===o)o.classList.remove('show');}));

document.getElementById('bookForm').addEventListener('submit', function(e) {
    if (!validateFutureDate('appointmentDate', 'dateError')) {
        e.preventDefault();
        return;
    }
    document.getElementById('bookBtn').textContent = '⏳ Đang đặt...';
    document.getElementById('bookBtn').disabled = true;
});
</script>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
