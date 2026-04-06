<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="container-fluid">
    <div class="row">
        <main class="main-content" style="width: 100%; max-width: 1200px; margin: 0 auto;">
            <div class="page-header">
                <div class="page-title">📋 Quản lý Hồ sơ Bệnh án</div>
            </div>

            <c:if test="${not empty success}"><div class="alert alert-success">${success}</div></c:if>

            <div class="card card-table">
                <table class="table">
                    <thead>
                        <tr>
                            <th>Mã BA</th>
                            <th>Mã Lịch Hẹn</th>
                            <th>Ngày Khám</th>
                            <th>Khách Hàng | Thú Cưng</th>
                            <th>Bác Sĩ</th>
                            <th>Chẩn Đoán</th>
                            <th>Thao Tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="r" items="${records}">
                        <tr>
                            <td>#${r.id}</td>
                            <td><a href="${pageContext.request.contextPath}/admin/appointments?id=${r.appointmentId}">#${r.appointmentId}</a></td>
                            <td>
                                <fmt:parseDate value="${r.createdAt}" pattern="yyyy-MM-dd'T'HH:mm" var="parsedDate" type="both" />
                                <fmt:formatDate pattern="dd/MM/yyyy HH:mm" value="${parsedDate}" />
                            </td>
                            <td>${r.customerName} <br><small>(${r.petName})</small></td>
                            <td>${r.doctorName}</td>
                            <td><div class="text-truncate" style="max-width:200px;" title="${r.diagnosis}">${r.diagnosis}</div></td>
                            <td>
                                <a href="${pageContext.request.contextPath}/admin/medical-records?action=view&id=${r.id}" class="btn btn-sm btn-outline">👁️ Xem</a>
                                <a href="${pageContext.request.contextPath}/admin/medical-records?action=edit&id=${r.id}" class="btn btn-sm btn-primary">✏️ Sửa</a>
                            </td>
                        </tr>
                        </c:forEach>
                        <c:if test="${empty records}">
                        <tr><td colspan="7" class="text-center">Không có bệnh án nào</td></tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </main>
    </div>
</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
