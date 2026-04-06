<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<style>
body { padding-top: 0 !important; }
.navbar { display: none; }
</style>
<div class="auth-page">
    <div class="auth-card" style="max-width:520px;">
        <div class="auth-logo">
            <div class="logo-icon">🐾</div>
            <h1>PetCare</h1>
            <p>Tạo tài khoản mới</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-danger">❌ ${error}</div>
        <% } %>

        <form method="post" action="${pageContext.request.contextPath}/register" id="regForm" novalidate>
            <div class="form-row">
                <div class="form-group">
                    <label class="form-label">Tên đăng nhập *</label>
                    <input type="text" name="username" class="form-control" placeholder="username" required minlength="3">
                </div>
                <div class="form-group">
                    <label class="form-label">Họ và tên *</label>
                    <input type="text" name="fullName" class="form-control" placeholder="Nguyễn Văn A" required>
                </div>
            </div>
            <div class="form-group">
                <label class="form-label">Email *</label>
                <input type="email" name="email" class="form-control" placeholder="email@gmail.com" required
                       pattern="[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$" title="Vui lòng nhập đúng định dạng email">
            </div>
            <div class="form-group">
                <label class="form-label">Số điện thoại</label>
                <input type="tel" name="phone" class="form-control" placeholder="0901234567"
                       pattern="[0-9]{10,11}" title="Số điện thoại phải từ 10 đến 11 chữ số">
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label class="form-label">Mật khẩu *</label>
                    <div style="position:relative;">
                        <input type="password" id="pw" name="password" class="form-control" placeholder="≥ 6 ký tự" required minlength="6"
                               pattern="(?=.*\d)(?=.*[a-z])(?=.*[A-Z]).{8,}" title="Mật khẩu phải chứa ít nhất một số và một chữ hoa và chữ thường, và ít nhất 8 ký tự trở lên">
                        <span class="togglePw" data-target="pw" style="position:absolute;right:10px;top:50%;transform:translateY(-50%);cursor:pointer;">👁️</span>
                    </div>
                </div>
                <div class="form-group">
                    <label class="form-label">Xác nhận mật khẩu *</label>
                    <div style="position:relative;">
                        <input type="password" id="pw2" name="confirmPassword" class="form-control" placeholder="Nhập lại" required>
                        <span class="togglePw" data-target="pw2" style="position:absolute;right:10px;top:50%;transform:translateY(-50%);cursor:pointer;">👁️</span>
                    </div>
                    <div class="form-error" id="pw2Err"></div>
                </div>
            </div>
            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;padding:12px;">
                ✅ Đăng ký
            </button>
        </form>
        <div class="auth-link">
            Đã có tài khoản? <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
        </div>
    </div>
</div>
<script>
document.getElementById('regForm').addEventListener('submit', function(e) {
    const pw = document.getElementById('pw').value;
    const pw2 = document.getElementById('pw2').value;
    const err = document.getElementById('pw2Err');
    if (pw !== pw2) { err.textContent = 'Mật khẩu không khớp!'; e.preventDefault(); }
    else err.textContent = '';
});

document.querySelectorAll('.togglePw').forEach(item => {
    item.addEventListener('click', function() {
        const targetId = this.getAttribute('data-target');
        const pwInput = document.getElementById(targetId);
        if(pwInput.type === 'password') {
            pwInput.type = 'text';
            this.textContent = '🙈';
        } else {
            pwInput.type = 'password';
            this.textContent = '👁️';
        }
    });
});
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
