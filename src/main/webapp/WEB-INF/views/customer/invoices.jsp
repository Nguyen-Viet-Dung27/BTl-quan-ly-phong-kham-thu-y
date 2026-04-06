<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">💰 Hóa đơn của tôi</div></div>
</div>

<div class="card" style="padding:0;overflow:hidden;">
<div class="table-wrap">
<table class="data-table">
    <thead><tr>
        <th>ID</th><th>Thú cưng</th><th>Bác sĩ</th><th>Tổng tiền</th><th>Trạng thái</th><th>Ngày tạo</th><th>Thao tác</th>
    </tr></thead>
    <tbody>
    <c:forEach var="inv" items="${invoices}">
    <tr>
        <td><strong style="color:var(--primary);">#${inv.id}</strong></td>
        <td>${inv.petName}</td>
        <td>${inv.doctorName}</td>
        <td><strong><fmt:formatNumber value="${inv.total}" pattern="#,###"/>đ</strong></td>
        <td><span class="badge badge-${inv.statusBadgeClass.replace('badge-','')}">${inv.statusDisplay}</span></td>
        <td>${inv.createdAt}</td>
        <td><a href="?id=${inv.id}" class="btn btn-secondary btn-sm">👁️ Chi tiết</a></td>
    </tr>
    </c:forEach>
    <c:if test="${empty invoices}">
    <tr><td colspan="7"><div class="empty-state"><span class="empty-icon">💰</span><h3>Chưa có hóa đơn nào</h3></div></td></tr>
    </c:if>
    </tbody>
</table>
</div>
</div>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
