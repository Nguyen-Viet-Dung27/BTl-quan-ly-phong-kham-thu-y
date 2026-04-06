<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="container-fluid">
    <div class="row">
<div class="row">
        <main class="main-content" style="width: 100%; max-width: 1200px; margin: 0 auto;">
            <div class="page-header">
                <div class="page-title">Chi tiết Hóa đơn #${invoice.id}</div>
                <div class="page-actions">
                    <button class="btn btn-secondary" onclick="window.print()">🖨️ In Hóa đơn</button>
                    <% if (loggedUser != null && loggedUser.getRole() == com.petcare.model.User.Role.ADMIN) { %>
                        <a href="${pageContext.request.contextPath}/admin/invoices" class="btn btn-outline">Quay lại</a>
                    <% } else { %>
                        <a href="${pageContext.request.contextPath}/customer/invoices" class="btn btn-outline">Quay lại</a>
                    <% } %>
                </div>
            </div>

            <div class="card" style="margin-bottom:20px;">
                <div class="card-body">
                    <div style="display: flex; justify-content: space-between; border-bottom: 2px dashed var(--border); padding-bottom: 20px; margin-bottom: 20px;">
                        <div>
                            <h2 style="margin:0 0 10px 0; color:var(--primary);">PetCare Clinic</h2>
                            <p style="margin:0; color:var(--text-mute);">Địa chỉ: 123 Đường Thú Y, Hà Nội</p>
                            <p style="margin:0; color:var(--text-mute);">Điện thoại: 0123 456 789</p>
                        </div>
                        <div style="text-align: right;">
                            <h3 style="margin:0 0 10px 0;">HÓA ĐƠN THANH TOÁN</h3>
                            <p style="margin:0;">Mã HĐ: <strong>${invoice.id}</strong></p>
                            <p style="margin:0;">Ngày lập: 
                                <fmt:parseDate value="${invoice.createdAt}" pattern="yyyy-MM-dd'T'HH:mm" var="parsedDate" type="both" />
                                <fmt:formatDate pattern="dd/MM/yyyy HH:mm" value="${parsedDate}" />
                            </p>
                            <p style="margin:0;">Trạng thái: 
                                <span class="badge ${invoice.statusBadgeClass}">${invoice.statusDisplay}</span>
                            </p>
                        </div>
                    </div>

                    <div style="display: flex; gap: 40px; margin-bottom: 30px;">
                        <div style="flex: 1;">
                            <h4 style="margin-top:0; border-bottom: 1px solid var(--border); padding-bottom: 5px;">Thông tin khách hàng</h4>
                            <p style="margin: 5px 0;">Khách hàng: <strong>${invoice.customerName}</strong></p>
                            <p style="margin: 5px 0;">Thú cưng: <strong>${invoice.petName}</strong></p>
                        </div>
                        <div style="flex: 1;">
                            <h4 style="margin-top:0; border-bottom: 1px solid var(--border); padding-bottom: 5px;">Thông tin dịch vụ</h4>
                            <p style="margin: 5px 0;">Bác sĩ phụ trách: <strong>${invoice.doctorName}</strong></p>
                            <p style="margin: 5px 0;">Mã lịch hẹn: <strong>#${invoice.appointmentId}</strong></p>
                        </div>
                    </div>

                    <h4>Chi tiết dịch vụ / Thuốc</h4>
                    <table class="table" style="margin-bottom: 30px;">
                        <thead>
                            <tr>
                                <th>STT</th>
                                <th>Mô tả</th>
                                <th style="text-align: right;">Số lượng</th>
                                <th style="text-align: right;">Đơn giá</th>
                                <th style="text-align: right;">Thành tiền</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty invoice.items}">
                                    <tr><td colspan="5" style="text-align:center;">Không có chi tiết mặt hàng</td></tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="item" items="${invoice.items}" varStatus="loop">
                                        <tr>
                                            <td>${loop.index + 1}</td>
                                            <td>${item.description}</td>
                                            <td style="text-align: right;">${item.quantity}</td>
                                            <td style="text-align: right;"><fmt:formatNumber value="${item.unitPrice}" type="number" maxFractionDigits="0"/>đ</td>
                                            <td style="text-align: right;"><strong><fmt:formatNumber value="${item.total}" type="number" maxFractionDigits="0"/>đ</strong></td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>

                    <div style="display: flex; justify-content: flex-end;">
                        <div style="width: 300px;">
                            <div style="display: flex; justify-content: space-between; padding: 5px 0;">
                                <span>Tạm tính:</span>
                                <strong><fmt:formatNumber value="${invoice.subtotal}" type="number" maxFractionDigits="0"/>đ</strong>
                            </div>
                            <div style="display: flex; justify-content: space-between; padding: 5px 0;">
                                <span>Thuế (VAT):</span>
                                <strong><fmt:formatNumber value="${invoice.tax}" type="number" maxFractionDigits="0"/>đ</strong>
                            </div>
                            <c:if test="${invoice.discount > 0}">
                            <div style="display: flex; justify-content: space-between; padding: 5px 0; color: var(--danger);">
                                <span>Giảm giá:</span>
                                <strong>-<fmt:formatNumber value="${invoice.discount}" type="number" maxFractionDigits="0"/>đ</strong>
                            </div>
                            </c:if>
                            <div style="display: flex; justify-content: space-between; padding: 10px 0; border-top: 2px solid var(--border); margin-top: 10px; font-size: 1.25em;">
                                <span><strong>Tổng cộng:</strong></span>
                                <strong style="color:var(--primary);"><fmt:formatNumber value="${invoice.total}" type="number" maxFractionDigits="0"/>đ</strong>
                            </div>
                        </div>
                    </div>

                    <% if (loggedUser != null && loggedUser.getRole() == com.petcare.model.User.Role.ADMIN && ((com.petcare.model.Invoice)request.getAttribute("invoice")).getStatus() == com.petcare.model.Invoice.Status.PENDING) { %>
                    <div style="margin-top: 30px; padding-top: 20px; border-top: 1px solid var(--border);">
                        <h4>Xử lý thanh toán</h4>
                        <form method="post" action="${pageContext.request.contextPath}/admin/invoices" style="display: flex; gap: 15px; align-items: flex-end;">
                            <input type="hidden" name="action" value="pay">
                            <input type="hidden" name="invoiceId" value="${invoice.id}">
                            <div class="form-group" style="margin-bottom: 0;">
                                <label class="form-label">Điểm tích lũy sử dụng</label>
                                <input type="number" name="pointsUsed" class="form-control" value="0" min="0">
                            </div>
                            <div class="form-group" style="margin-bottom: 0;">
                                <label class="form-label">Phương thức TT</label>
                                <select name="paymentMethod" class="form-control">
                                    <option value="CASH">Tiền mặt</option>
                                    <option value="BANK_TRANSFER">Chuyển khoản</option>
                                </select>
                            </div>
                            <button type="submit" class="btn btn-success">✅ Xác nhận Đã thanh toán</button>
                        </form>
                    </div>
                    <% } %>

                    <div style="text-align: center; margin-top: 50px; font-style: italic; color: var(--text-mute);">
                        Cảm ơn quý khách đã sử dụng dịch vụ của PetCare Clinic!
                    </div>
                </div>
            </div>
        </main>
    </div>
</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
