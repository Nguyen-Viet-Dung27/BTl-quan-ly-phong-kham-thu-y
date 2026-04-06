<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<!-- Login page — no sidebar layout -->
<style>
body { padding-top: 0 !important; }
.navbar { display: none; }
</style>
<div class="auth-page">
    <div class="auth-card">
        <div class="auth-logo">
            <div class="logo-icon">🐾</div>
            <h1>PetCare</h1>
            <p>Phòng khám thú y uy tín</p>
        </div>

        <% if (request.getParameter("error") != null && request.getParameter("error").equals("session")) { %>
        <div class="alert alert-warning">⚠️ Phiên đăng nhập đã hết hạn.</div>
        <% } %>
        <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-danger">❌ ${error}</div>
        <% } %>
        <% if (request.getAttribute("success") != null) { %>
        <div class="alert alert-success">✅ ${success}</div>
        <% } %>

        <form method="post" action="${pageContext.request.contextPath}/login" id="loginForm" novalidate>
            <div class="form-group">
                <label class="form-label" for="username">Tên đăng nhập</label>
                <input type="text" id="username" name="username" class="form-control"
                       placeholder="Nhập tên đăng nhập" value="${username}" required autocomplete="username">
                <div class="form-error" id="usernameError"></div>
            </div>
            <div class="form-group">
                <label class="form-label" for="password">Mật khẩu</label>
                <div style="position:relative;">
                    <input type="password" id="password" name="password" class="form-control"
                           placeholder="Nhập mật khẩu" required autocomplete="current-password">
                    <span id="togglePw" style="position:absolute;right:10px;top:50%;transform:translateY(-50%);cursor:pointer;">👁️</span>
                </div>
                <div class="form-error" id="passwordError"></div>
                <div style="text-align:right; margin-top:5px; font-size:0.85rem;">
                    <a href="${pageContext.request.contextPath}/forgot-password">Quên mật khẩu?</a>
                </div>
            </div>
            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;padding:12px;" id="loginBtn">
                🔐 Đăng nhập
            </button>
        </form>

        <div class="auth-divider">hoặc</div>

        <div class="auth-link">
            Chưa có tài khoản? <a href="${pageContext.request.contextPath}/register">Đăng ký ngay</a>
        </div>

        <div style="margin-top:20px;padding:14px;background:var(--surface2);border-radius:var(--radius-sm);font-size:12px;color:var(--text-mute);">
            <strong>Demo accounts:</strong><br>
            👑 Admin: <code>For Admin</code><br>
            👨‍⚕️ Bác sĩ: <code>For Doctor</code><br>
            👤 Khách hàng: <code>For Customer</code>
        </div>

        <div class="auth-link" style="margin-top:12px;">
            <a href="${pageContext.request.contextPath}/">← Về trang chủ</a>
        </div>
    </div>
</div>

<script>
document.getElementById('loginForm').addEventListener('submit', function(e) {
    let valid = true;
    const username = document.getElementById('username');
    const password = document.getElementById('password');
    const uErr = document.getElementById('usernameError');
    const pErr = document.getElementById('passwordError');
    uErr.textContent = ''; pErr.textContent = '';
    if (!username.value.trim()) { uErr.textContent = 'Vui lòng nhập tên đăng nhập'; valid = false; }
    if (!password.value) { pErr.textContent = 'Vui lòng nhập mật khẩu'; valid = false; }
    if (!valid) e.preventDefault();
    else {
        const btn = document.getElementById('loginBtn');
        btn.textContent = '⏳ Đang đăng nhập...';
        btn.disabled = true;
    }
});

document.getElementById('togglePw').addEventListener('click', function() {
    const pwInput = document.getElementById('password');
    if(pwInput.type === 'password') {
        pwInput.type = 'text';
        this.textContent = '🙈';
    } else {
        pwInput.type = 'password';
        this.textContent = '👁️';
    }
});
</script>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
