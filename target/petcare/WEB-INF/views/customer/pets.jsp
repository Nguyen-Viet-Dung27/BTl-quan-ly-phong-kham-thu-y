<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">🐾 Thú cưng của tôi</div></div>
    <button class="btn btn-primary" onclick="openModal('createModal')">➕ Thêm thú cưng</button>
</div>
<c:if test="${not empty success}"><div class="alert alert-success">✅ ${success}</div></c:if>
<c:if test="${not empty error}"><div class="alert alert-danger">❌ ${error}</div></c:if>

<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:20px;">
<c:forEach var="p" items="${pets}">
<div class="card" style="text-align:center;">
    <div style="font-size:60px;margin-bottom:12px;">${p.speciesEmoji}</div>
    <div class="fw-bold" style="font-size:18px;">${p.name}</div>
    <div class="text-mute" style="margin:4px 0;">${p.species} · ${p.breed}</div>
    <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin:12px 0;text-align:left;">
        <div style="background:var(--surface2);border-radius:8px;padding:8px;"><div class="text-mute" style="font-size:10px;">TUỔI</div><div class="fw-bold">${p.age} tuổi</div></div>
        <div style="background:var(--surface2);border-radius:8px;padding:8px;"><div class="text-mute" style="font-size:10px;">CÂN NẶNG</div><div class="fw-bold">${p.weight} kg</div></div>
    </div>
    <c:if test="${not empty p.notes}"><div class="text-mute" style="font-size:12px;margin-bottom:12px;">${p.notes}</div></c:if>
    <div class="flex gap-8" style="justify-content:center;">
        <button class="btn btn-secondary btn-sm edit-btn"
            data-id="${p.id}"
            data-name="${p.name}"
            data-species="${p.species}"
            data-breed="${p.breed}"
            data-age="${p.age}"
            data-weight="${p.weight}"
            data-notes="${p.notes}">✏️ Sửa</button>
        <form method="post" action="${pageContext.request.contextPath}/customer/pets" style="display:inline;">
            <input type="hidden" name="action" value="delete"><input type="hidden" name="id" value="${p.id}">
            <button type="submit" class="btn btn-danger btn-sm" onclick="return confirm('Xóa thú cưng?')">🗑️</button>
        </form>
        <a href="${pageContext.request.contextPath}/customer/appointments" class="btn btn-primary btn-sm">📅 Đặt lịch</a>
    </div>
</div>
</c:forEach>

<div class="card" style="text-align:center;border:2px dashed var(--border);background:transparent;cursor:pointer;" onclick="openModal('createModal')">
    <div style="font-size:48px;margin-bottom:12px;color:var(--primary);">➕</div>
    <div class="fw-bold" style="color:var(--primary);">Thêm thú cưng mới</div>
</div>
</div>

<!-- CREATE MODAL -->
<div class="modal-overlay" id="createModal">
<div class="modal">
    <div class="modal-header"><div class="modal-title">➕ Thêm thú cưng</div><button class="modal-close" onclick="closeModal('createModal')">✕</button></div>
    <form method="post" action="${pageContext.request.contextPath}/customer/pets">
        <input type="hidden" name="action" value="create">
        <div class="form-group"><label class="form-label">Tên *</label><input name="name" class="form-control" placeholder="Milo, Kitty..." required></div>
        <div class="form-row">
            <div class="form-group">
                <label class="form-label">Loài *</label>
                <select name="species" class="form-control" required>
                    <option value="Chó">🐶 Chó</option><option value="Mèo">🐱 Mèo</option>
                    <option value="Thỏ">🐰 Thỏ</option><option value="Chim">🐦 Chim</option><option value="Khác">🐾 Khác</option>
                </select>
            </div>
            <div class="form-group"><label class="form-label">Giống</label><input name="breed" class="form-control" placeholder="Golden, Corgi..."></div>
        </div>
        <div class="form-row">
            <div class="form-group"><label class="form-label">Tuổi</label><input type="number" name="age" class="form-control" value="1" min="0"></div>
            <div class="form-group"><label class="form-label">Cân nặng (kg)</label><input type="number" step="0.1" name="weight" class="form-control" value="3.0" min="0"></div>
        </div>
        <div class="form-group"><label class="form-label">Ghi chú</label><textarea name="notes" class="form-control" style="min-height:70px;"></textarea></div>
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
    <div class="modal-header"><div class="modal-title">✏️ Chỉnh sửa thú cưng</div><button class="modal-close" onclick="closeModal('editModal')">✕</button></div>
    <form method="post" action="${pageContext.request.contextPath}/customer/pets">
        <input type="hidden" name="action" value="update"><input type="hidden" name="id" id="editPetId">
        <div class="form-group"><label class="form-label">Tên *</label><input id="editName" name="name" class="form-control" required></div>
        <div class="form-row">
            <div class="form-group"><label class="form-label">Loài</label><input id="editSpecies" name="species" class="form-control"></div>
            <div class="form-group"><label class="form-label">Giống</label><input id="editBreed" name="breed" class="form-control"></div>
        </div>
        <div class="form-row">
            <div class="form-group"><label class="form-label">Tuổi</label><input type="number" id="editAge" name="age" class="form-control" min="0"></div>
            <div class="form-group"><label class="form-label">Cân nặng (kg)</label><input type="number" step="0.1" id="editWeight" name="weight" class="form-control" min="0"></div>
        </div>
        <div class="form-group"><label class="form-label">Ghi chú</label><textarea id="editNotes" name="notes" class="form-control" style="min-height:70px;"></textarea></div>
        <div class="flex gap-12" style="justify-content:flex-end;">
            <button type="button" class="btn btn-secondary" onclick="closeModal('editModal')">Hủy</button>
            <button type="submit" class="btn btn-primary">💾 Lưu</button>
        </div>
    </form>
</div>
</div>

<script>
function openModal(id){document.getElementById(id).classList.add('show');}
function closeModal(id){document.getElementById(id).classList.remove('show');}
document.querySelectorAll('.edit-btn').forEach(function(btn){
    btn.addEventListener('click',function(){
        var d=this.dataset;
        document.getElementById('editPetId').value=d.id;
        document.getElementById('editName').value=d.name;
        document.getElementById('editSpecies').value=d.species;
        document.getElementById('editBreed').value=d.breed;
        document.getElementById('editAge').value=d.age;
        document.getElementById('editWeight').value=d.weight;
        document.getElementById('editNotes').value=d.notes;
        openModal('editModal');
    });
});
document.querySelectorAll('.modal-overlay').forEach(o=>o.addEventListener('click',e=>{if(e.target===o)o.classList.remove('show');}));
</script>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
