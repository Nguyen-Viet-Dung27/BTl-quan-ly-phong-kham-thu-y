<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">💊 Quản lý Đơn thuốc</div></div>
    <a href="${pageContext.request.contextPath}/doctor/medical-records" class="btn btn-secondary">← Quay lại Bệnh án</a>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-danger" style="margin-bottom:20px;">${error}</div>
</c:if>

<div class="card" style="margin-bottom:20px;">
    <div class="card-title" style="margin-bottom:16px;">🐾 Bệnh án #${record.id} - ${record.petName}</div>
    <p><strong>Chẩn đoán:</strong> ${record.diagnosis}</p>
    <p><strong>Bác sĩ:</strong> ${record.doctorName}</p>
</div>

<div class="card">
    <div class="card-title" style="margin-bottom:16px;">Danh sách Thuốc đã kê</div>
    <c:choose>
    <c:when test="${not empty prescriptions}">
    <div class="table-wrap"><table class="data-table">
        <thead>
            <tr>
                <th>Thuốc</th>
                <th>Số lượng</th>
                <th>Liều dùng</th>
                <th>Đơn giá</th>
                <th>Thành tiền</th>
                <th>Thao tác</th>
            </tr>
        </thead>
        <tbody>
        <c:forEach var="p" items="${prescriptions}">
        <tr>
            <td><strong>${p.medicineName}</strong><br><small class="text-mute">${p.medicineUnit}</small></td>
            <td>${p.quantity}</td>
            <td>${p.dosage}</td>
            <td><fmt:formatNumber value="${p.medicinePrice}" pattern="#,###"/>đ</td>
            <td><strong><fmt:formatNumber value="${p.total}" pattern="#,###"/>đ</strong></td>
            <td>
                <form method="post" action="${pageContext.request.contextPath}/doctor/prescriptions" style="display:inline;" onsubmit="return confirm('Bạn có chắc chắn muốn xóa thuốc này khỏi đơn?');">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" value="${p.id}">
                    <input type="hidden" name="mrId" value="${record.id}">
                    <button type="submit" class="btn btn-danger btn-sm">🗑️ Xóa</button>
                </form>
            </td>
        </tr>
        </c:forEach>
        </tbody>
    </table></div>
    </c:when>
    <c:otherwise>
        <div class="empty-state" style="padding:24px;"><span class="empty-icon">💊</span><p>Chưa có thuốc nào được kê cho bệnh án này.</p></div>
    </c:otherwise>
    </c:choose>
</div>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
