<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>

<div class="container-fluid">
    <div class="row">
<div class="row">

        <main class="main-content" style="width: 100%; max-width: 1200px; margin: 0 auto;">
            <div class="page-header">
                <div class="page-title">Quản lý Tài Khoản</div>
            </div>

            <c:if test="${not empty success}">
                <div class="alert alert-success mt-3">${success}</div>
            </c:if>

            <div class="card" style="margin-top: 20px;">
                <div class="card-body">
                    <table class="table">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Tên đăng nhập</th>
                                <th>Mật khẩu</th>
                                <th>Họ Tên</th>
                                <th>Email</th>
                                <th>Vai trò</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="user" items="${users}">
                                <tr>
                                    <td>${user.id}</td>
                                    <td>${user.username}</td>
                                    <td>${user.password}</td>
                                    <td>${user.fullName}</td>
                                    <td>${user.email}</td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${user.role == 'ADMIN'}"><span class="badge badge-danger">ADMIN</span></c:when>
                                            <c:when test="${user.role == 'DOCTOR'}"><span class="badge badge-primary">BÁC SĨ</span></c:when>
                                            <c:otherwise><span class="badge badge-secondary">KHÁCH HÀNG</span></c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <button class="btn btn-sm btn-primary" onclick="editUser('${user.id}', '${user.email}', '${fn:escapeXml(user.fullName)}', '${user.phone}', '${user.password}')">Sửa</button>
                                        <form action="${pageContext.request.contextPath}/admin/users" method="post" style="display:inline;" onsubmit="return confirm('Bạn có chắc chắn muốn xóa tài khoản này không?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="${user.id}">
                                            <button type="submit" class="btn btn-sm btn-danger">Xóa</button>
                                        </form>
                                    </td>
                                </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                </div>
            </div>

<!-- Modal Sửa Tài Khoản -->
<div id="editModal" class="modal" style="display:none; position:fixed; z-index:9999; left:0; top:0; width:100%; height:100%; background:rgba(0,0,0,0.5); align-items:center; justify-content:center;">
    <div style="background:#fff; padding:20px; border-radius:8px; width:400px; max-width:90%;">
        <h3 style="margin-top:0;">Sửa Thông Tin Tài Khoản</h3>
        <form method="post" action="${pageContext.request.contextPath}/admin/users">
            <input type="hidden" name="action" value="update">
            <input type="hidden" id="editUserId" name="id">
            <div class="form-group">
                <label>Họ Tên</label>
                <input type="text" id="editFullName" name="fullName" class="form-control" required>
            </div>
            <div class="form-group">
                <label>Email</label>
                <input type="email" id="editEmail" name="email" class="form-control" required>
            </div>
            <div class="form-group">
                <label>Số điện thoại</label>
                <input type="text" id="editPhone" name="phone" class="form-control">
            </div>
            <div class="form-group">
                <label>Đổi Mật khẩu (hoặc để trống nếu không đổi)</label>
                <input type="text" id="editPassword" name="password" class="form-control">
            </div>
            <div style="display:flex; gap:10px; justify-content:flex-end;">
                <button type="button" class="btn btn-secondary" onclick="closeEditModal()">Hủy</button>
                <button type="submit" class="btn btn-primary">Cập nhật</button>
            </div>
        </form>
    </div>
</div>

<script>
function editUser(id, email, name, phone, pass) {
    document.getElementById('editUserId').value = id;
    document.getElementById('editEmail').value = email;
    document.getElementById('editFullName').value = name;
    document.getElementById('editPhone').value = phone || '';
    document.getElementById('editPassword').value = pass;
    document.getElementById('editModal').style.display = 'flex';
}
function closeEditModal() {
    document.getElementById('editModal').style.display = 'none';
}
</script>

        </main>
    </div>
</div>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
