<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">💰 Quản lý Hóa đơn</div>
        <div class="page-subtitle">${pagination.totalRecords} hóa đơn</div>
    </div>
    <div class="flex gap-8">
        <a href="${pageContext.request.contextPath}/admin/export?type=invoices&format=excel" class="btn btn-secondary btn-sm">📥 Excel</a>
        <a href="${pageContext.request.contextPath}/admin/export?type=invoices&format=pdf" class="btn btn-secondary btn-sm">📄 PDF</a>
    </div>
</div>

<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>

<div class="card" style="padding:0;overflow:hidden;">
<div class="table-wrap">
<table class="data-table">
    <thead><tr>
        <th>ID</th><th>Khách hàng</th><th>Thú cưng</th><th>Bác sĩ</th><th>Tổng tiền</th><th>Trạng thái</th><th>Thao tác</th>
    </tr></thead>
    <tbody>
    <c:forEach var="inv" items="${invoices}">
    <tr>
        <td><a href="?id=${inv.id}" class="fw-bold" style="color:var(--primary);">#${inv.id}</a></td>
        <td>${inv.customerName}</td>
        <td>${inv.petName}</td>
        <td>${inv.doctorName}</td>
        <td><strong style="color:var(--primary);"><fmt:formatNumber value="${inv.total}" pattern="#,###"/>đ</strong></td>
        <td><span class="badge badge-${inv.statusBadgeClass.replace('badge-','')}">${inv.statusDisplay}</span></td>
        <td>
            <c:if test="${inv.status.name() == 'PENDING'}">
                <button class="btn btn-success btn-sm" onclick="openPayModal(${inv.id}, ${inv.total}, ${inv.customerId})">💳 Thanh toán</button>
            </c:if>
            <a href="?id=${inv.id}" class="btn btn-secondary btn-sm">👁️ Chi tiết</a>
        </td>
    </tr>
    </c:forEach>
    <c:if test="${empty invoices}">
    <tr><td colspan="7"><div class="empty-state"><span class="empty-icon">💰</span><h3>Chưa có hóa đơn nào</h3></div></td></tr>
    </c:if>
    </tbody>
</table>
</div>
<c:if test="${pagination.totalPages > 1}">
<div class="pagination" style="padding:16px;">
    <c:if test="${pagination.hasPrevious}"><a class="page-btn" href="?page=${pagination.previousPage}">←</a></c:if>
    <c:forEach begin="1" end="${pagination.totalPages}" var="i">
        <a class="page-btn ${i == pagination.currentPage ? 'active' : ''}" href="?page=${i}">${i}</a>
    </c:forEach>
    <c:if test="${pagination.hasNext}"><a class="page-btn" href="?page=${pagination.nextPage}">→</a></c:if>
</div>
</c:if>
</div>

<!-- Payment Modal -->
<div class="modal-overlay" id="payModal">
<div class="modal">
    <div class="modal-header">
        <div class="modal-title">💳 Thanh toán Hóa đơn</div>
        <button class="modal-close" onclick="document.getElementById('payModal').classList.remove('show')">✕</button>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/admin/invoices">
        <input type="hidden" name="action" value="pay">
        <input type="hidden" name="invoiceId" id="payInvoiceId">
        <div class="form-group">
            <label class="form-label">Tổng tiền</label>
            <input type="text" id="payTotal" class="form-control" readonly style="background:var(--surface2);font-weight:700;">
        </div>
        <div class="form-group">
            <label class="form-label">Phương thức thanh toán</label>
            <select name="paymentMethod" class="form-control" id="payMethod">
                <option value="CASH">💵 Tiền mặt</option>
                <option value="BANK_TRANSFER">🏦 Chuyển khoản</option>
                <option value="LOYALTY_POINTS">⭐ Điểm thưởng</option>
                <option value="MIXED">🔀 Kết hợp</option>
            </select>
        </div>
        <div class="form-group">
            <label class="form-label">Điểm thưởng sử dụng (1 điểm = 1,000đ)</label>
            <input type="number" name="pointsUsed" id="pointsUsed" class="form-control" value="0" min="0">
        </div>
        <div class="flex gap-12" style="justify-content:flex-end;margin-top:8px;">
            <button type="button" class="btn btn-secondary" onclick="document.getElementById('payModal').classList.remove('show')">Hủy</button>
            <button type="submit" class="btn btn-success">✅ Xác nhận thanh toán</button>
        </div>
    </form>
</div>
</div>

<script>
function openPayModal(id, total, customerId) {
    document.getElementById('payInvoiceId').value = id;
    document.getElementById('payTotal').value = new Intl.NumberFormat('vi-VN').format(total) + 'đ';
    document.getElementById('payModal').classList.add('show');
}
document.getElementById('payModal').addEventListener('click', e => {
    if (e.target === document.getElementById('payModal')) document.getElementById('payModal').classList.remove('show');
});
</script>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
