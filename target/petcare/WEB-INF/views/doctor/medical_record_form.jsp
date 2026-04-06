<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div>
        <div class="page-title">📋 Ghi Bệnh án</div>
        <div class="page-subtitle">Lịch hẹn #${appointment.id} — ${appointment.petName} (${appointment.petSpecies})</div>
    </div>
    <a href="${pageContext.request.contextPath}/doctor/appointments" class="btn btn-secondary">← Quay lại</a>
</div>

<!-- AI Suggestions -->
<c:if test="${not empty aiDiagnoses}">
<div class="ai-box" style="margin-bottom:20px;">
    <div class="ai-box-title">🤖 Gợi ý AI dựa trên lý do khám: "${appointment.reason}"</div>
    <c:forEach var="d" items="${aiDiagnoses}">
    <div class="ai-item">🔍 <span>${d}</span></div>
    </c:forEach>
    <c:if test="${not empty aiServices}">
    <div style="margin-top:8px;font-size:12px;color:var(--text-mute);">💡 Dịch vụ đề xuất: 
        <c:forEach var="svc" items="${aiServices}" varStatus="st">
            ${svc}${!st.last ? ', ' : ''}
        </c:forEach>
    </div>
    </c:if>
</div>
</c:if>

<form method="post" action="${pageContext.request.contextPath}/doctor/medical-records">
    <input type="hidden" name="appointmentId" value="${appointment.id}">

    <div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:20px;">
    <div class="card">
        <div class="card-title" style="margin-bottom:16px;">📝 Thông tin khám</div>
        <div class="form-group">
            <label class="form-label">Triệu chứng</label>
            <textarea name="symptoms" class="form-control" placeholder="Mô tả triệu chứng của bệnh nhân..." required></textarea>
        </div>
        <div class="form-group">
            <label class="form-label">Chẩn đoán *</label>
            <input name="diagnosis" class="form-control" placeholder="Nhập chẩn đoán bệnh..." required id="diagnosisInput">
        </div>
        <div class="form-group">
            <label class="form-label">Phương pháp điều trị</label>
            <textarea name="treatment" class="form-control" placeholder="Kế hoạch điều trị..."></textarea>
        </div>
        <div class="form-group">
            <label class="form-label">Ghi chú thêm</label>
            <textarea name="notes" class="form-control" placeholder="Lưu ý cho bệnh nhân..."></textarea>
        </div>
    </div>

    <div class="card">
        <div class="card-title" style="margin-bottom:16px;">🔬 Chỉ số sinh lý</div>
        <div class="form-group">
            <label class="form-label">Cân nặng (kg)</label>
            <input type="number" name="weight" class="form-control" step="0.1" min="0" placeholder="VD: 4.5">
        </div>
        <div class="form-group">
            <label class="form-label">Nhiệt độ (°C)</label>
            <input type="number" name="temperature" class="form-control" step="0.1" min="35" max="43" placeholder="VD: 38.5">
        </div>
        <div class="form-group">
            <label class="form-label">Ngày tái khám</label>
            <input type="date" name="followUpDate" class="form-control" min="<%=java.time.LocalDate.now().plusDays(1)%>">
        </div>
    </div>
    </div>

    <!-- Prescriptions -->
    <div class="card" style="margin-bottom:20px;">
        <div class="card-header">
            <div class="card-title">💊 Kê đơn thuốc</div>
            <button type="button" class="btn btn-outline btn-sm" onclick="addPrescriptionRow()">➕ Thêm thuốc</button>
        </div>
        <div id="prescriptionRows">
            <div class="presc-row" style="display:grid;grid-template-columns:2fr 1fr 2fr auto;gap:12px;align-items:flex-end;margin-bottom:12px;">
                <div>
                    <label class="form-label">Tên thuốc</label>
                    <select name="medicineId" class="form-control">
                        <option value="">-- Chọn thuốc --</option>
                        <c:forEach var="m" items="${medicines}">
                            <option value="${m.id}">${m.name} (${m.unit} - ${m.pricePerUnit}đ)</option>
                        </c:forEach>
                    </select>
                </div>
                <div>
                    <label class="form-label">Số lượng</label>
                    <input type="number" name="quantity" class="form-control" value="1" min="1">
                </div>
                <div>
                    <label class="form-label">Liều dùng</label>
                    <input name="dosage" class="form-control" placeholder="VD: 1 viên/ngày, sau ăn">
                </div>
                <div>
                    <button type="button" class="btn btn-danger btn-sm" onclick="this.closest('.presc-row').remove()">🗑️</button>
                </div>
            </div>
        </div>
    </div>

    <div class="flex gap-12" style="margin-bottom: 150px;">
        <a href="${pageContext.request.contextPath}/doctor/appointments" class="btn btn-secondary">Hủy</a>
        <button type="submit" class="btn btn-primary">💾 Lưu Bệnh án</button>
    </div>
</form>

<script>
// Medicines JSON for AI feature
const medicineOptions = `<option value="">-- Chọn thuốc --</option>
<c:forEach var="m" items="${medicines}"><option value="${m.id}">${m.name} (${m.unit} - <fmt:formatNumber value="${m.pricePerUnit}" pattern="#,###"/>đ)</option>
</c:forEach>`;

function addPrescriptionRow() {
    const container = document.getElementById('prescriptionRows');
    const row = document.createElement('div');
    row.className = 'presc-row';
    row.style.cssText = 'display:grid;grid-template-columns:2fr 1fr 2fr auto;gap:12px;align-items:flex-end;margin-bottom:12px;';
    row.innerHTML = `
        <div><label class="form-label">Tên thuốc</label><select name="medicineId" class="form-control">` + medicineOptions + `</select></div>
        <div><label class="form-label">Số lượng</label><input type="number" name="quantity" class="form-control" value="1" min="1"></div>
        <div><label class="form-label">Liều dùng</label><input name="dosage" class="form-control" placeholder="VD: 2 viên/ngày"></div>
        <div><button type="button" class="btn btn-danger btn-sm" onclick="this.closest('.presc-row').remove()">🗑️</button></div>`;
    
    // Thêm lên đầu danh sách để không bị đẩy xuống dưới cùng
    container.insertBefore(row, container.firstChild);
}

// Auto-fill diagnosis from AI suggestions
document.querySelectorAll('.ai-item').forEach(item => {
    item.style.cursor = 'pointer';
    item.addEventListener('click', () => {
        document.getElementById('diagnosisInput').value = item.querySelector('span').textContent;
    });
    item.title = 'Nhấn để chọn chẩn đoán này';
});
</script>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
