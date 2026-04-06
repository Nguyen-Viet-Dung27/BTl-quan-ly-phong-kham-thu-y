<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<style>
body { padding-top: 0 !important; }
.navbar { display: none; }
</style>
<div class="auth-page">
    <div class="auth-card">
        <div class="auth-logo">
            <div class="logo-icon">🔑</div>
            <h1>PetCare</h1>
            <p>Quên mật khẩu</p>
        </div>

        <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-danger">❌ ${error}</div>
        <% } %>
        <% if (request.getAttribute("success") != null) { %>
        <div class="alert alert-success">✅ ${success}</div>
        <% } %>

        <form method="post" action="${pageContext.request.contextPath}/forgot-password">
            <div class="form-group">
                <label class="form-label" for="email">Nhập Email của bạn</label>
                <input type="email" id="email" name="email" class="form-control"
                       placeholder="email@gmail.com" required autocomplete="email">
            </div>
            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;padding:12px;">
                🔄 Khôi phục mật khẩu
            </button>
        </form>

        <div class="auth-link" style="margin-top:20px;">
            Nhớ mật khẩu? <a href="${pageContext.request.contextPath}/login">Đăng nhập</a>
        </div>
    </div>
</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
