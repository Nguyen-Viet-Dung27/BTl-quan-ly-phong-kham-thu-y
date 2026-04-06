<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">👤 Hồ sơ cá nhân</div></div>
</div>
<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger">❌ ${error}</div></c:if>

<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;">
<!-- Profile info -->
<div class="card">
    <div class="card-title" style="margin-bottom:20px;">📝 Thông tin cơ bản</div>
    <div style="text-align:center;margin-bottom:24px;">
        <div class="user-avatar" style="width:80px;height:80px;font-size:28px;margin:auto;margin-bottom:12px;">${profile.avatarInitials}</div>
        <div class="fw-bold" style="font-size:18px;">${profile.fullName}</div>
        <div class="badge badge-primary" style="margin-top:4px;">${profile.roleDisplay}</div>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/profile">
        <input type="hidden" name="action" value="update">
        <div class="form-group"><label class="form-label">Họ và tên</label><input name="fullName" class="form-control" value="${profile.fullName}" required></div>
        <div class="form-group"><label class="form-label">Email</label><input type="email" name="email" class="form-control" value="${profile.email}" required></div>
        <div class="form-group"><label class="form-label">Số điện thoại</label><input name="phone" class="form-control" value="${profile.phone}"></div>
        <div class="form-group"><label class="form-label">Tên đăng nhập</label><input class="form-control" value="${profile.username}" readonly style="background:var(--surface2);"></div>
        <c:if test="${profile.role.name() == 'CUSTOMER'}">
        <div style="background:var(--surface2);border-radius:var(--radius-sm);padding:14px;margin-bottom:16px;">
            <span style="font-weight:700;">⭐ Điểm thưởng:</span> <span style="color:var(--primary);font-weight:800;font-size:18px;">${profile.loyaltyPoints}</span> điểm
            <div class="text-mute" style="font-size:12px;">1 điểm = 1,000đ giảm giá</div>
        </div>
        </c:if>
        <button type="submit" class="btn btn-primary">💾 Cập nhật hồ sơ</button>
    </form>
</div>

<!-- Change password -->
<div class="card">
    <div class="card-title" style="margin-bottom:20px;">🔒 Đổi mật khẩu</div>
    <form method="post" action="${pageContext.request.contextPath}/profile">
        <input type="hidden" name="action" value="password">
        <div class="form-group"><label class="form-label">Mật khẩu hiện tại</label><input type="password" name="currentPassword" class="form-control" required></div>
        <div class="form-group"><label class="form-label">Mật khẩu mới</label><input type="password" id="newPw" name="newPassword" class="form-control" required minlength="6"></div>
        <div class="form-group"><label class="form-label">Xác nhận mật khẩu mới</label><input type="password" id="confirmPw" class="form-control"><div class="form-error" id="confirmErr"></div></div>
        <button type="submit" class="btn btn-warning">🔒 Đổi mật khẩu</button>
    </form>
</div>
</div>

</div></div>
<script>
document.querySelector('form[action*="profile"]:last-of-type')?.addEventListener('submit', function(e) {
    const np = document.getElementById('newPw')?.value;
    const cp = document.getElementById('confirmPw')?.value;
    if (np !== cp) { document.getElementById('confirmErr').textContent = 'Mật khẩu không khớp!'; e.preventDefault(); }
});
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
