<%@ page contentType="text/html;charset=UTF-8" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div style="max-width:800px;margin:auto;padding:100px 24px 60px;">
<h1 style="font-size:36px;font-weight:800;margin-bottom:32px;text-align:center;">📞 Liên hệ chúng tôi</h1>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:32px;">
    <div class="card" style="text-align:center;"><div style="font-size:36px;margin-bottom:12px;">📍</div><h3>Địa chỉ</h3><p class="text-mute" style="margin-top:8px;">123 Đường Thú Cưng, Quận 1, TP. Hồ Chí Minh</p></div>
    <div class="card" style="text-align:center;"><div style="font-size:36px;margin-bottom:12px;">📱</div><h3>Điện thoại</h3><p class="text-mute" style="margin-top:8px;"><a href="tel:0901234567" style="color:var(--primary);">0901 234 567</a></p></div>
    <div class="card" style="text-align:center;"><div style="font-size:36px;margin-bottom:12px;">📧</div><h3>Email</h3><p class="text-mute" style="margin-top:8px;"><a href="mailto:info@petcare.vn" style="color:var(--primary);">info@petcare.vn</a></p></div>
    <div class="card" style="text-align:center;"><div style="font-size:36px;margin-bottom:12px;">⏰</div><h3>Giờ làm việc</h3><p class="text-mute" style="margin-top:8px;">T2-T6: 8:00 - 17:30<br>T7: 8:00 - 12:00</p></div>
</div>
<div class="card">
    <h3 style="margin-bottom:20px;">💌 Gửi tin nhắn</h3>
    <div class="form-group"><label class="form-label">Họ và tên</label><input class="form-control" placeholder="Nguyễn Văn A"></div>
    <div class="form-group"><label class="form-label">Email</label><input type="email" class="form-control" placeholder="email@gmail.com"></div>
    <div class="form-group"><label class="form-label">Tin nhắn</label><textarea class="form-control" rows="4" placeholder="Nội dung..."></textarea></div>
    <button class="btn btn-primary" onclick="alert('Cảm ơn! Chúng tôi sẽ liên hệ lại sớm nhất.')">📨 Gửi tin nhắn</button>
</div>
</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
