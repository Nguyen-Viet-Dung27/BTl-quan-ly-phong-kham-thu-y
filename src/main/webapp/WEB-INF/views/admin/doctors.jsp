<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">👨‍⚕️ Quản lý Bác sĩ</div>
        <div class="page-subtitle">Danh sách và quản lý thông tin bác sĩ</div>
    </div>
    <button class="btn btn-primary" onclick="openModal('createModal')">➕ Thêm Bác sĩ</button>
</div>

<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger">❌ ${error}</div></c:if>

<div class="card" style="padding:0;overflow:hidden;">
<div class="table-wrap">
<table class="data-table">
    <thead><tr>
        <th>ID</th><th>Bác sĩ</th><th>Chuyên khoa</th><th>Kinh nghiệm</th><th>Phí khám</th><th>Trạng thái</th><th>Thao tác</th>
    </tr></thead>
    <tbody>
    <c:forEach var="d" items="${doctors}">
    <tr>
        <td>#${d.userId}</td>
        <td>
            <div class="flex gap-12">
                <div class="user-avatar" style="width:40px;height:40px;font-size:15px;flex-shrink:0;">
                    <c:choose>
                        <c:when test="${not empty d.avatarUrl}"><img src="${pageContext.request.contextPath}/${d.avatarUrl}" alt=""></c:when>
                        <c:otherwise>${d.fullName.substring(0,1)}</c:otherwise>
                    </c:choose>
                </div>
                <div>
                    <div class="fw-bold">${d.fullName}</div>
                    <div class="text-mute" style="font-size:12px;">${d.email}</div>
                </div>
            </div>
        </td>
        <td>${d.specialization}</td>
        <td>${d.experienceYears} năm</td>
        <td><strong><fmt:formatNumber value="${d.consultationFee}" pattern="#,###"/>đ</strong></td>
        <td>
            <c:choose>
                <c:when test="${d.active}"><span class="badge badge-success">✓ Hoạt động</span></c:when>
                <c:otherwise><span class="badge badge-danger">✗ Ngưng HĐ</span></c:otherwise>
            </c:choose>
        </td>
        <td>
            <div class="flex gap-8">
                <button class="btn btn-secondary btn-sm edit-btn"
                    data-id="${d.userId}"
                    data-fullname="${fn:escapeXml(d.fullName)}"
                    data-email="${fn:escapeXml(d.email)}"
                    data-phone="${fn:escapeXml(d.phone)}"
                    data-spec="${fn:escapeXml(d.specialization)}"
                    data-bio="${fn:escapeXml(d.bio)}"
                    data-exp="${d.experienceYears}"
                    data-fee="${d.consultationFee}">✏️ Sửa</button>
                <c:choose>
                <c:when test="${d.active}">
                    <form method="post" action="${pageContext.request.contextPath}/admin/doctors" style="display:inline;">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="id" value="${d.userId}">
                        <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Vô hiệu hóa bác sĩ này?')">⛔ Khóa</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <form method="post" action="${pageContext.request.contextPath}/admin/doctors" style="display:inline;">
                        <input type="hidden" name="action" value="activate">
                        <input type="hidden" name="id" value="${d.userId}">
                        <button type="submit" class="btn btn-success btn-sm">✅ Kích hoạt</button>
                    </form>
                </c:otherwise>
                </c:choose>
            </div>
        </td>
    </tr>
    </c:forEach>
    <c:if test="${empty doctors}">
    <tr><td colspan="7">
        <div class="empty-state"><span class="empty-icon">👨‍⚕️</span><h3>Chưa có bác sĩ nào</h3><p>Bấm "Thêm Bác sĩ" để tạo mới.</p></div>
    </td></tr>
    </c:if>
    </tbody>
</table>
</div><!-- /table-wrap -->

<!-- Pagination -->
<c:if test="${pagination.totalPages > 1}">
<div class="pagination" style="padding:16px;">
    <c:if test="${pagination.hasPrevious}"><a class="page-btn" href="?page=${pagination.previousPage}">←</a></c:if>
    <c:forEach begin="1" end="${pagination.totalPages}" var="i">
        <a class="page-btn ${i == pagination.currentPage ? 'active' : ''}" href="?page=${i}">${i}</a>
    </c:forEach>
    <c:if test="${pagination.hasNext}"><a class="page-btn" href="?page=${pagination.nextPage}">→</a></c:if>
</div>
</c:if>
</div><!-- /card -->

<!-- ═══ CREATE MODAL ═══ -->
<div class="modal-overlay" id="createModal">
<div class="modal modal-lg">
    <div class="modal-header">
        <div class="modal-title">➕ Thêm Bác sĩ Mới</div>
        <button class="modal-close" onclick="closeModal('createModal')">✕</button>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/admin/doctors">
        <input type="hidden" name="action" value="create">
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Tên đăng nhập *</label>
                <input name="username" class="form-control" placeholder="doctor_name" required>
            </div>
            <div class="form-group">
                <label class="form-label">Mật khẩu *</label>
                <input type="password" name="password" class="form-control" placeholder="≥ 6 ký tự" required minlength="6">
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Họ và tên *</label>
                <input name="fullName" class="form-control" placeholder="BS. Nguyễn Văn A" required>
            </div>
            <div class="form-group">
                <label class="form-label">Email *</label>
                <input type="email" name="email" class="form-control" placeholder="doctor@petcare.vn" required>
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Số điện thoại</label>
                <input name="phone" class="form-control" placeholder="0901234567">
            </div>
            <div class="form-group">
                <label class="form-label">Chuyên khoa</label>
                <input name="specialization" class="form-control" placeholder="Nội khoa thú y">
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Kinh nghiệm (năm)</label>
                <input type="number" name="experienceYears" class="form-control" value="0" min="0">
            </div>
            <div class="form-group">
                <label class="form-label">Phí khám (VND)</label>
                <input type="number" name="consultationFee" class="form-control" value="200000" min="0">
            </div>
        </div>
        <div class="form-group">
            <label class="form-label">Giới thiệu</label>
            <textarea name="bio" class="form-control" placeholder="Mô tả kinh nghiệm và chuyên môn..."></textarea>
        </div>
        <div class="flex gap-12" style="justify-content:flex-end;margin-top:8px;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('createModal')">Hủy</button>
            <button type="submit" class="btn btn-primary">➕ Tạo Bác sĩ</button>
        </div>
    </form>
</div>
</div>

<!-- ═══ EDIT MODAL ═══ -->
<div class="modal-overlay" id="editModal">
<div class="modal modal-lg">
    <div class="modal-header">
        <div class="modal-title">✏️ Chỉnh sửa Bác sĩ</div>
        <button class="modal-close" onclick="closeModal('editModal')">✕</button>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/admin/doctors">
        <input type="hidden" name="action" value="update">
        <input type="hidden" name="userId" id="editUserId">
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Họ và tên *</label>
                <input id="editFullName" name="fullName" class="form-control" required>
            </div>
            <div class="form-group">
                <label class="form-label">Email *</label>
                <input type="email" id="editEmail" name="email" class="form-control" required>
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Số điện thoại</label>
                <input id="editPhone" name="phone" class="form-control">
            </div>
            <div class="form-group">
                <label class="form-label">Chuyên khoa</label>
                <input id="editSpec" name="specialization" class="form-control">
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Kinh nghiệm (năm)</label>
                <input type="number" id="editExp" name="experienceYears" class="form-control" min="0">
            </div>
            <div class="form-group">
                <label class="form-label">Phí khám (VND)</label>
                <input type="number" id="editFee" name="consultationFee" class="form-control" min="0">
            </div>
        </div>
        <div class="form-group">
            <label class="form-label">Giới thiệu</label>
            <textarea id="editBio" name="bio" class="form-control"></textarea>
        </div>
        <div class="form-group">
            <label class="form-label">Mật khẩu mới (để trống nếu không đổi)</label>
            <input type="password" name="newPassword" class="form-control" placeholder="Nhập mật khẩu mới...">
        </div>
        <div class="flex gap-12" style="justify-content:flex-end;margin-top:8px;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('editModal')">Hủy</button>
            <button type="submit" class="btn btn-primary">💾 Lưu thay đổi</button>
        </div>
    </form>
</div>
</div>

<!-- Server data for editing -->
<c:if test="${not empty editDoctor}">
    <div id="serverEditDoctorData" style="display:none;"
         data-id="${editDoctor.userId}"
         data-fullname="${fn:escapeXml(editDoctor.fullName)}"
         data-email="${fn:escapeXml(editDoctor.email)}"
         data-phone="${fn:escapeXml(editDoctor.phone)}"
         data-spec="${fn:escapeXml(editDoctor.specialization)}"
         data-bio="${fn:escapeXml(editDoctor.bio)}"
         data-exp="${editDoctor.experienceYears}"
         data-fee="${editDoctor.consultationFee}">
    </div>
</c:if>

<script>
function openModal(id) { document.getElementById(id).classList.add('show'); }
function closeModal(id) { document.getElementById(id).classList.remove('show'); }
document.querySelectorAll('.edit-btn').forEach(function(btn){
    btn.addEventListener('click',function(){
        var d = this.dataset;
        document.getElementById('editUserId').value = d.id;
        document.getElementById('editFullName').value = d.fullname;
        document.getElementById('editEmail').value = d.email;
        document.getElementById('editPhone').value = d.phone;
        document.getElementById('editSpec').value = d.spec;
        document.getElementById('editBio').value = d.bio;
        document.getElementById('editExp').value = d.exp;
        document.getElementById('editFee').value = d.fee;
        openModal('editModal');
    });
});
// Close on overlay click
document.querySelectorAll('.modal-overlay').forEach(o => {
    o.addEventListener('click', e => { if (e.target === o) o.classList.remove('show'); });
});
// Pre-open edit modal if error
var serverData = document.getElementById('serverEditDoctorData');
if (serverData) {
    var d = serverData.dataset;
    document.getElementById('editUserId').value = d.id;
    document.getElementById('editFullName').value = d.fullname;
    document.getElementById('editEmail').value = d.email;
    document.getElementById('editPhone').value = d.phone;
    document.getElementById('editSpec').value = d.spec;
    document.getElementById('editBio').value = d.bio;
    document.getElementById('editExp').value = d.exp;
    document.getElementById('editFee').value = d.fee;
    openModal('editModal');
}
</script>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
