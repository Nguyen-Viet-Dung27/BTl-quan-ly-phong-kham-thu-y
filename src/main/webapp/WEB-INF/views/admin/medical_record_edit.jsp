<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="container-fluid">
    <div class="row">
        <main class="main-content" style="width: 100%; max-width: 1200px; margin: 0 auto;">
            <div class="page-header">
                <div class="page-title">✏️ Chỉnh sửa Bệnh án #${record.id}</div>
                <a href="${pageContext.request.contextPath}/admin/medical-records" class="btn btn-secondary">← Quay lại</a>
            </div>

            <form method="post" action="${pageContext.request.contextPath}/admin/medical-records">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="id" value="${record.id}">

                <div style="display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-bottom:20px;">
                    <div class="card">
                        <div class="card-title" style="margin-bottom:16px;">📝 Thông tin khám</div>
                        <div class="form-group">
                            <label class="form-label">Triệu chứng</label>
                            <textarea name="symptoms" class="form-control" required>${record.symptoms}</textarea>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Chẩn đoán *</label>
                            <input name="diagnosis" class="form-control" value="${record.diagnosis}" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Phương pháp điều trị</label>
                            <textarea name="treatment" class="form-control">${record.treatment}</textarea>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Ghi chú thêm</label>
                            <textarea name="notes" class="form-control">${record.notes}</textarea>
                        </div>
                    </div>

                    <div class="card">
                        <div class="card-title" style="margin-bottom:16px;">🔬 Chỉ số sinh lý</div>
                        <div class="form-group">
                            <label class="form-label">Cân nặng (kg)</label>
                            <input type="number" name="weight" class="form-control" step="0.1" min="0" value="${record.weight}">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Nhiệt độ (°C)</label>
                            <input type="number" name="temperature" class="form-control" step="0.1" min="35" max="43" value="${record.temperature}">
                        </div>
                        <div class="form-group">
                            <label class="form-label">Ngày tái khám</label>
                            <input type="date" name="followUpDate" class="form-control" value="${record.followUpDate}">
                        </div>
                        <div style="margin-top: 20px; font-size: 0.9em; color: var(--text-mute);">
                            Lưu ý: Quản trị viên chỉ có thể chỉnh sửa thông tin chẩn đoán và chỉ số sức khỏe. Để chỉnh sửa đơn thuốc, bác sĩ cần lập đơn thuốc bổ sung.
                        </div>
                    </div>
                </div>

                <div class="flex gap-12 justify-content-end">
                    <a href="${pageContext.request.contextPath}/admin/medical-records" class="btn btn-secondary">Hủy</a>
                    <button type="submit" class="btn btn-primary">💾 Cập nhật Bệnh án</button>
                </div>
            </form>
        </main>
    </div>
</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
