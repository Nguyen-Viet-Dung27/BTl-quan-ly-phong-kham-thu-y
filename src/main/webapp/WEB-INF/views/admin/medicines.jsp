<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">💊 Quản lý Thuốc / Kho dược</div>
        <div class="page-subtitle">${pagination.totalRecords} loại thuốc</div>
    </div>
    <button class="btn btn-primary" onclick="openModal('createModal')">➕ Thêm thuốc</button>
</div>

<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger">❌ ${error}</div></c:if>

<div class="card" style="padding:0;overflow:hidden;">
<div class="table-wrap">
<table class="data-table">
    <thead><tr>
        <th>ID</th><th>Tên thuốc</th><th>Danh mục</th><th>Đơn vị</th><th>Giá/ĐVT</th><th>Tồn kho</th><th>Thao tác</th>
    </tr></thead>
    <tbody>
    <c:forEach var="m" items="${medicines}">
    <tr>
        <td>#${m.id}</td>
        <td>
            <div class="fw-bold">${m.name}</div>
            <div class="text-mute" style="font-size:12px;">${m.description}</div>
        </td>
        <td><span class="badge badge-secondary">${m.category}</span></td>
        <td>${m.unit}</td>
        <td><strong><fmt:formatNumber value="${m.pricePerUnit}" pattern="#,###"/>đ</strong></td>
        <td>
            <c:choose>
                <c:when test="${m.lowStock}"><span class="badge badge-danger">⚠️ ${m.stockQuantity}</span></c:when>
                <c:otherwise><span class="badge badge-success">${m.stockQuantity}</span></c:otherwise>
            </c:choose>
        </td>
        <td>
            <div class="flex gap-8">
                <button class="btn btn-secondary btn-sm edit-btn"
                    data-id="${m.id}"
                    data-name="${fn:escapeXml(m.name)}"
                    data-unit="${fn:escapeXml(m.unit)}"
                    data-price="${m.pricePerUnit}"
                    data-stock="${m.stockQuantity}"
                    data-desc="${fn:escapeXml(m.description)}"
                    data-cat="${fn:escapeXml(m.category)}">✏️ Sửa</button>
                <form method="post" action="${pageContext.request.contextPath}/admin/medicines" style="display:inline;">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="id" value="${m.id}">
                    <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Xóa thuốc này?')">🗑️</button>
                </form>
            </div>
        </td>
    </tr>
    </c:forEach>
    <c:if test="${empty medicines}">
    <tr><td colspan="7"><div class="empty-state"><span class="empty-icon">💊</span><h3>Chưa có thuốc nào</h3></div></td></tr>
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

<!-- CREATE MODAL -->
<div class="modal-overlay" id="createModal">
<div class="modal">
    <div class="modal-header">
        <div class="modal-title">➕ Thêm Thuốc</div>
        <button class="modal-close" onclick="closeModal('createModal')">✕</button>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/admin/medicines">
        <input type="hidden" name="action" value="create">
        <div class="form-group">
            <label class="form-label">Tên thuốc *</label>
            <input name="name" class="form-control" placeholder="Amoxicillin 250mg" required>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Đơn vị</label>
                <input name="unit" class="form-control" placeholder="viên / ống / gói" value="viên">
            </div>
            <div class="form-group">
                <label class="form-label">Danh mục</label>
                <select name="category" class="form-control">
                    <option>Kháng sinh</option><option>Vaccine</option><option>Phòng ký sinh</option>
                    <option>Giảm đau</option><option>Vitamin</option><option>Tiêu hóa</option>
                    <option>Chống viêm</option><option>Dịch truyền</option><option>Dinh dưỡng</option><option>Khác</option>
                </select>
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Giá/ĐVT (VND)</label>
                <input type="number" name="pricePerUnit" class="form-control" min="0" required placeholder="5000">
            </div>
            <div class="form-group">
                <label class="form-label">Tồn kho</label>
                <input type="number" name="stockQuantity" class="form-control" min="0" value="0">
            </div>
        </div>
        <div class="form-group">
            <label class="form-label">Mô tả</label>
            <textarea name="description" class="form-control" style="min-height:80px;"></textarea>
        </div>
        <div class="flex gap-12" style="justify-content:flex-end;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('createModal')">Hủy</button>
            <button type="submit" class="btn btn-primary">➕ Thêm</button>
        </div>
    </form>
</div>
</div>

<!-- EDIT MODAL -->
<div class="modal-overlay" id="editModal">
<div class="modal">
    <div class="modal-header">
        <div class="modal-title">✏️ Chỉnh sửa Thuốc</div>
        <button class="modal-close" onclick="closeModal('editModal')">✕</button>
    </div>
    <form method="post" action="${pageContext.request.contextPath}/admin/medicines">
        <input type="hidden" name="action" value="update">
        <input type="hidden" name="id" id="editId">
        <div class="form-group">
            <label class="form-label">Tên thuốc *</label>
            <input id="editName" name="name" class="form-control" required>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Đơn vị</label>
                <input id="editUnit" name="unit" class="form-control">
            </div>
            <div class="form-group">
                <label class="form-label">Danh mục</label>
                <input id="editCat" name="category" class="form-control">
            </div>
        </div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Giá/ĐVT</label>
                <input type="number" id="editPrice" name="pricePerUnit" class="form-control" min="0">
            </div>
            <div class="form-group">
                <label class="form-label">Tồn kho</label>
                <input type="number" id="editStock" name="stockQuantity" class="form-control" min="0">
            </div>
        </div>
        <div class="form-group">
            <label class="form-label">Mô tả</label>
            <textarea id="editDesc" name="description" class="form-control" style="min-height:80px;"></textarea>
        </div>
        <div class="flex gap-12" style="justify-content:flex-end;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('editModal')">Hủy</button>
            <button type="submit" class="btn btn-primary">💾 Lưu</button>
        </div>
    </form>
</div>
</div>

<!-- Server data for editing -->
<c:if test="${not empty editMedicine}">
    <div id="serverEditMedicineData" style="display:none;"
         data-id="${editMedicine.id}"
         data-name="${fn:escapeXml(editMedicine.name)}"
         data-unit="${fn:escapeXml(editMedicine.unit)}"
         data-price="${editMedicine.pricePerUnit}"
         data-stock="${editMedicine.stockQuantity}"
         data-desc="${fn:escapeXml(editMedicine.description)}"
         data-cat="${fn:escapeXml(editMedicine.category)}">
    </div>
</c:if>

<script>
function openModal(id) { document.getElementById(id).classList.add('show'); }
function closeModal(id) { document.getElementById(id).classList.remove('show'); }
document.querySelectorAll('.edit-btn').forEach(function(btn){
    btn.addEventListener('click',function(){
        var d = this.dataset;
        document.getElementById('editId').value = d.id;
        document.getElementById('editName').value = d.name;
        document.getElementById('editUnit').value = d.unit;
        document.getElementById('editPrice').value = d.price;
        document.getElementById('editStock').value = d.stock;
        document.getElementById('editDesc').value = d.desc;
        document.getElementById('editCat').value = d.cat;
        openModal('editModal');
    });
});
document.querySelectorAll('.modal-overlay').forEach(o=>o.addEventListener('click',e=>{if(e.target===o)o.classList.remove('show');}));

var serverMedData = document.getElementById('serverEditMedicineData');
if (serverMedData) {
    var d = serverMedData.dataset;
    document.getElementById('editId').value = d.id;
    document.getElementById('editName').value = d.name;
    document.getElementById('editUnit').value = d.unit;
    document.getElementById('editPrice').value = d.price;
    document.getElementById('editStock').value = d.stock;
    document.getElementById('editDesc').value = d.desc;
    document.getElementById('editCat').value = d.cat;
    openModal('editModal');
}
</script>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
