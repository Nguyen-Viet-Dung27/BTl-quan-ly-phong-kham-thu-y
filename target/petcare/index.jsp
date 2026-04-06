<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<style>
body { padding-top: 0; }
.main-navbar { display: none; }
</style>

<!-- Public Navbar -->
<nav style="position:fixed;top:0;left:0;right:0;height:68px;background:rgba(255,255,255,.95);backdrop-filter:blur(12px);border-bottom:1px solid var(--border);display:flex;align-items:center;padding:0 40px;z-index:1000;gap:16px;box-shadow:var(--shadow-sm);">
    <a href="${pageContext.request.contextPath}/" style="font-weight:800;font-size:20px;color:var(--primary);text-decoration:none;display:flex;align-items:center;gap:8px;">
        <span style="width:36px;height:36px;background:var(--primary);border-radius:10px;display:flex;align-items:center;justify-content:center;font-size:18px;">🐾</span>PetCare
    </a>
    <div style="flex:1;display:flex;gap:4px;justify-content:center;">
        <a href="#features" style="padding:8px 14px;border-radius:8px;color:var(--text-mute);text-decoration:none;font-weight:500;">Tính năng</a>
        <a href="${pageContext.request.contextPath}/doctors-list" style="padding:8px 14px;border-radius:8px;color:var(--text-mute);text-decoration:none;font-weight:500;">Bác sĩ</a>
        <a href="${pageContext.request.contextPath}/about" style="padding:8px 14px;border-radius:8px;color:var(--text-mute);text-decoration:none;font-weight:500;">Giới thiệu</a>
        <a href="${pageContext.request.contextPath}/contact" style="padding:8px 14px;border-radius:8px;color:var(--text-mute);text-decoration:none;font-weight:500;">Liên hệ</a>
    </div>
    <div style="display:flex;gap:8px;">
        <a href="${pageContext.request.contextPath}/login" style="padding:9px 18px;border-radius:8px;border:1.5px solid var(--primary);color:var(--primary);text-decoration:none;font-weight:600;font-size:13.5px;">Đăng nhập</a>
        <a href="${pageContext.request.contextPath}/register" style="padding:9px 18px;border-radius:8px;background:var(--primary);color:#fff;text-decoration:none;font-weight:600;font-size:13.5px;">Đăng ký miễn phí</a>
    </div>
</nav>

<!-- HERO -->
<section class="hero">
    <div class="hero-body">
        <div class="hero-text">
            <h1>Chăm sóc <span>thú cưng</span><br>tốt nhất cho bé yêu</h1>
            <p>Hệ thống quản lý phòng khám thú y hiện đại — Đặt lịch online, theo dõi sức khỏe, nhận gợi ý AI chăm sóc thú cưng.</p>
            <div class="hero-actions">
                <a href="${pageContext.request.contextPath}/register" class="btn-hero-primary">🐾 Bắt đầu miễn phí</a>
                <a href="${pageContext.request.contextPath}/login" class="btn-hero-outline">🔐 Đăng nhập</a>
            </div>
            <div style="margin-top:32px;display:flex;gap:24px;">
                <div style="text-align:center;"><div style="font-size:24px;font-weight:800;color:#FFD700;">500+</div><div style="opacity:.8;font-size:13px;">Thú cưng chăm sóc</div></div>
                <div style="text-align:center;"><div style="font-size:24px;font-weight:800;color:#FFD700;">4.9⭐</div><div style="opacity:.8;font-size:13px;">Đánh giá TB</div></div>
            </div>
        </div>
        <div class="hero-img" style="font-size:160px;flex:0 0 auto;">🐾</div>
    </div>
</section>

<!-- FEATURES -->
<section class="features" id="features">
    <div style="text-align:center;margin-bottom:48px;">
        <h2 style="font-size:36px;font-weight:800;">Tính năng nổi bật</h2>
        <p style="color:var(--text-mute);font-size:16px;margin-top:10px;">Tất cả những gì bạn cần để chăm sóc thú cưng</p>
    </div>
    <div class="features-grid">
        <div class="feature-card"><div class="feature-icon">📅</div><div class="feature-title">Đặt lịch online</div><div class="feature-desc">Chọn bác sĩ, slot thời gian và đặt lịch ngay trong 30 giây</div></div>
        <div class="feature-card"><div class="feature-icon">🤖</div><div class="feature-title">AI chẩn đoán</div><div class="feature-desc">Gợi ý bệnh và dịch vụ phù hợp dựa trên triệu chứng và lịch sử</div></div>
        <div class="feature-card"><div class="feature-icon">💊</div><div class="feature-title">Kê đơn thuốc</div><div class="feature-desc">Bác sĩ kê đơn thuốc chính xác từ kho dược, tự động tính tiền</div></div>
        <div class="feature-card"><div class="feature-icon">💰</div><div class="feature-title">Hóa đơn tự động</div><div class="feature-desc">Hóa đơn tự tạo khi hoàn thành khám, tích điểm thưởng</div></div>
        <div class="feature-card"><div class="feature-icon">📈</div><div class="feature-title">Báo cáo thống kê</div><div class="feature-desc">Dashboard tổng quan doanh thu, lịch hẹn, tỷ lệ quay lại</div></div>
        <div class="feature-card"><div class="feature-icon">🔔</div><div class="feature-title">Nhắc lịch tự động</div><div class="feature-desc">Thông báo trước 24 giờ, nhắc tiêm phòng định kỳ</div></div>
        <div class="feature-card"><div class="feature-icon">⭐</div><div class="feature-title">Điểm thưởng</div><div class="feature-desc">Tích điểm mỗi lần khám, đổi điểm giảm giá hóa đơn</div></div>
        <div class="feature-card"><div class="feature-icon">📊</div><div class="feature-title">Xuất Excel/PDF</div><div class="feature-desc">Xuất báo cáo doanh thu và danh sách hóa đơn ra file</div></div>
    </div>
</section>

<!-- DOCTORS PREVIEW -->
<section style="padding:80px 60px;background:var(--surface);text-align:center;">
    <h2 style="font-size:36px;font-weight:800;margin-bottom:8px;">Đội ngũ Bác sĩ tiêu biểu</h2>
    <p style="color:var(--text-mute);margin-bottom:48px;">Chuyên gia hàng đầu trong chăm sóc thú cưng</p>
    <div class="doctor-grid" style="max-width:900px;margin:auto;">
        <div class="doctor-card">
            <div class="doctor-avatar-lg">NM</div>
            <div class="doctor-name">BS. Nguyễn Văn Minh</div>
            <div class="doctor-spec">Nội khoa thú y · 10 năm KN</div>
            <div class="doctor-fee">250,000đ/lượt</div>
            <span class="badge badge-success">⭐ 4.8</span>
        </div>
        <div class="doctor-card">
            <div class="doctor-avatar-lg">TL</div>
            <div class="doctor-name">BS. Trần Thị Lan</div>
            <div class="doctor-spec">Ngoại khoa & Phẫu thuật · 8 năm KN</div>
            <div class="doctor-fee">350,000đ/lượt</div>
            <span class="badge badge-success">⭐ 4.9</span>
        </div>
        <div class="doctor-card">
            <div class="doctor-avatar-lg">LT</div>
            <div class="doctor-name">BS. Lê Văn Tuấn</div>
            <div class="doctor-spec">Da liễu & Dinh dưỡng · 6 năm KN</div>
            <div class="doctor-fee">200,000đ/lượt</div>
            <span class="badge badge-success">⭐ 4.7</span>
        </div>
    </div>
    <div style="margin-top:32px;">
        <a href="${pageContext.request.contextPath}/register" style="display:inline-flex;align-items:center;gap:8px;background:linear-gradient(135deg,var(--primary),var(--primary-dark));color:#fff;padding:14px 32px;border-radius:50px;font-weight:700;font-size:15px;text-decoration:none;">📅 Đặt lịch ngay hôm nay →</a>
    </div>
</section>

<!-- FOOTER -->
<footer style="background:var(--text);color:rgba(255,255,255,.7);padding:40px 60px;text-align:center;">
    <div style="font-size:24px;margin-bottom:8px;">🐾 PetCare</div>
    <p style="margin-bottom:16px;">Phòng khám thú y uy tín — Chăm sóc tận tình</p>
    <div style="display:flex;gap:24px;justify-content:center;flex-wrap:wrap;margin-bottom:16px;">
        <a href="${pageContext.request.contextPath}/about" style="color:rgba(255,255,255,.7);text-decoration:none;">Giới thiệu</a>
        <a href="${pageContext.request.contextPath}/doctors-list" style="color:rgba(255,255,255,.7);text-decoration:none;">Bác sĩ</a>
        <a href="${pageContext.request.contextPath}/policy" style="color:rgba(255,255,255,.7);text-decoration:none;">Chính sách</a>
        <a href="${pageContext.request.contextPath}/contact" style="color:rgba(255,255,255,.7);text-decoration:none;">Liên hệ</a>
    </div>
    <div style="font-size:13px;opacity:.5;">© 2025 PetCare Clinic. All rights reserved.</div>
</footer>

<%@ include file="/WEB-INF/views/common/footer.jsp" %>
