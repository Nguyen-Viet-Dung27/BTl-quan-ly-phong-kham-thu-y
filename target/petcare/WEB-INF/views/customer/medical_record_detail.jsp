<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">📋 Chi tiết Bệnh án #${record.id}</div></div>
    <div style="display:flex; gap:10px;">
        <button class="btn btn-secondary" onclick="window.print()">🖨️ In bệnh án</button>
        <a href="${pageContext.request.contextPath}/customer/medical-records" class="btn btn-outline">← Quay lại</a>
    </div>
</div>

<div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:20px;">
<div class="card">
    <div class="card-title" style="margin-bottom:16px;">🐾 Thông tin thăm khám</div>
    <table style="width:100%;">
        <tr><td class="text-mute" style="padding:6px 0;width:40%;">Thú cưng</td><td><strong>${record.petName}</strong> (${record.petSpecies})</td></tr>
        <tr><td class="text-mute" style="padding:6px 0;">Bác sĩ phụ trách</td><td>${record.doctorName}</td></tr>
        <tr><td class="text-mute" style="padding:6px 0;">Ngày khám</td>
            <td>
                <fmt:parseDate value="${record.createdAt}" pattern="yyyy-MM-dd'T'HH:mm" var="parsedDate" type="both" />
                <fmt:formatDate pattern="dd/MM/yyyy HH:mm" value="${parsedDate}" />
            </td>
        </tr>
        <tr><td class="text-mute" style="padding:6px 0;">Cân nặng</td><td>${record.weight} kg</td></tr>
        <tr><td class="text-mute" style="padding:6px 0;">Nhiệt độ</td><td>${record.temperature}°C</td></tr>
        <tr><td class="text-mute" style="padding:6px 0;">Tái khám</td><td><c:choose><c:when test="${not empty record.followUpDate}"><span class="badge badge-warning">${record.followUpDate}</span></c:when><c:otherwise>—</c:otherwise></c:choose></td></tr>
    </table>
</div>
<div class="card">
    <div class="card-title" style="margin-bottom:16px;">📝 Ý kiến của Bác sĩ</div>
    <div style="margin-bottom:12px;"><div class="text-mute" style="font-size:12px;margin-bottom:4px;">TRIỆU CHỨNG</div><div>${record.symptoms}</div></div>
    <div style="margin-bottom:12px;"><div class="text-mute" style="font-size:12px;margin-bottom:4px;">CHẨN ĐOÁN</div><div style="color:var(--primary);font-weight:700;">${record.diagnosis}</div></div>
    <div style="margin-bottom:12px;"><div class="text-mute" style="font-size:12px;margin-bottom:4px;">HƯỚNG ĐIỀU TRỊ</div><div>${record.treatment}</div></div>
    <c:if test="${not empty record.notes}"><div><div class="text-mute" style="font-size:12px;margin-bottom:4px;">DẶN DÒ TỪ BÁC SĨ</div><div>${record.notes}</div></div></c:if>
</div>
</div>

<!-- Prescriptions -->
<div class="card">
    <div class="card-title" style="margin-bottom:16px;">💊 Đơn thuốc đã chuẩn đoán</div>
    <c:choose>
    <c:when test="${not empty prescriptions}">
    <div class="table-wrap"><table class="data-table">
        <thead><tr><th>Tên Thuốc</th><th>Số lượng cần mua</th><th>Chỉ định / Liều dùng</th></tr></thead>
        <tbody>
        <c:forEach var="p" items="${prescriptions}">
        <tr>
            <td><strong>${p.medicineName}</strong></td>
            <td><span class="badge badge-success">${p.quantity} <small style="font-weight:normal;">${p.medicineUnit}</small></span></td>
            <td>${p.dosage}</td>
        </tr>
        </c:forEach>
        </tbody>
    </table></div>
    </c:when>
    <c:otherwise><div class="empty-state" style="padding:24px;"><span class="empty-icon">💊</span><p>Bác sĩ không kê đơn thuốc cho lần khám này.</p></div></c:otherwise>
    </c:choose>
</div>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
