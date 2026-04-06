<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div style="max-width:900px;margin:auto;padding:100px 24px 60px;">

<div style="text-align:center;margin-bottom:48px;">
    <h1 style="font-size:40px;font-weight:800;color:var(--primary);">🐾 PetCare Clinic</h1>
    <p style="font-size:18px;color:var(--text-mute);">Phòng khám thú y uy tín hàng đầu tại Việt Nam</p>
</div>

<div style="display:grid;grid-template-columns:1fr 1fr;gap:32px;margin-bottom:48px;">
    <div>
        <h2 style="font-size:28px;font-weight:800;margin-bottom:16px;">Về chúng tôi</h2>
        <p style="line-height:1.8;color:var(--text-mute);">PetCare Clinic được thành lập năm 2020 với sứ mệnh mang đến dịch vụ chăm sóc thú y chất lượng cao và tận tâm. Chúng tôi tin rằng thú cưng xứng đáng được nhận sự chăm sóc tốt nhất từ đội ngũ bác sĩ giàu kinh nghiệm và yêu nghề.</p>
        <br>
        <p style="line-height:1.8;color:var(--text-mute);">Với hơn 500 thú cưng đã được chăm sóc và đội ngũ 3 bác sĩ chuyên khoa, chúng tôi cam kết đồng hành cùng bạn trong việc bảo vệ sức khỏe của người bạn nhỏ.</p>
    </div>
    <div style="font-size:120px;display:flex;align-items:center;justify-content:center;">🏥</div>
</div>

<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:20px;margin-bottom:48px;">
    <div class="card" style="text-align:center;">
        <div style="font-size:40px;margin-bottom:12px;">🏆</div>
        <div style="font-size:28px;font-weight:800;color:var(--primary);">5+</div>
        <div class="text-mute">Năm kinh nghiệm</div>
    </div>
    <div class="card" style="text-align:center;">
        <div style="font-size:40px;margin-bottom:12px;">🐾</div>
        <div style="font-size:28px;font-weight:800;color:var(--primary);">500+</div>
        <div class="text-mute">Thú cưng được chăm sóc</div>
    </div>
    <div class="card" style="text-align:center;">
        <div style="font-size:40px;margin-bottom:12px;">⭐</div>
        <div style="font-size:28px;font-weight:800;color:var(--primary);">4.9</div>
        <div class="text-mute">Đánh giá trung bình</div>
    </div>
</div>

<div style="text-align:center;">
    <a href="${pageContext.request.contextPath}/customer/appointments" class="btn btn-primary btn-lg">📅 Đặt lịch khám ngay</a>
</div>

</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
