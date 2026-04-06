<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">📋 Danh sách Bệnh án</div></div>
</div>
<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>

<div class="card" style="padding:0;overflow:hidden;">
<div class="table-wrap">
<table class="data-table">
    <thead><tr>
        <th>ID</th><th>Thú cưng</th><th>Khách hàng</th><th>Chẩn đoán</th><th>Ngày khám</th><th>Tái khám</th><th>Thao tác</th>
    </tr></thead>
    <tbody>
    <c:forEach var="r" items="${records}">
    <tr>
        <td>#${r.id}</td>
        <td><strong>${r.petName}</strong><br><small class="text-mute">${r.petSpecies}</small></td>
        <td>${r.customerName}</td>
        <td style="max-width:200px;" class="text-truncate"><span style="color:var(--primary);">${r.diagnosis}</span></td>
        <td>${r.createdAt}</td>
        <td>
            <c:choose>
                <c:when test="${not empty r.followUpDate}"><span class="badge badge-warning">${r.followUpDate}</span></c:when>
                <c:otherwise><span class="text-mute">—</span></c:otherwise>
            </c:choose>
        </td>
        <td>
            <a href="${pageContext.request.contextPath}/doctor/medical-records?action=view&id=${r.id}" class="btn btn-secondary btn-sm">👁️ Xem</a>
            <a href="${pageContext.request.contextPath}/doctor/prescriptions?mrId=${r.id}" class="btn btn-outline btn-sm">💊 Đơn thuốc</a>
        </td>
    </tr>
    </c:forEach>
    <c:if test="${empty records}">
    <tr><td colspan="7"><div class="empty-state"><span class="empty-icon">📋</span><h3>Chưa có bệnh án nào</h3></div></td></tr>
    </c:if>
    </tbody>
</table>
</div>
</div>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
