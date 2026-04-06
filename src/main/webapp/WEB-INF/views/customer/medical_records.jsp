<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">📋 Bệnh án của thú cưng</div></div>
</div>

<div class="card">
    <div class="card-title" style="margin-bottom:16px;">Lịch sử khám chữa bệnh</div>
    <c:choose>
    <c:when test="${not empty records}">
    <div class="table-wrap"><table class="data-table">
        <thead>
            <tr>
                <th>Ngày khám</th>
                <th>Thú cưng</th>
                <th>Bác sĩ</th>
                <th>Chẩn đoán bệnh</th>
                <th>Tái khám</th>
                <th>Thao tác</th>
            </tr>
        </thead>
        <tbody>
        <c:forEach var="mr" items="${records}">
        <tr>
            <td>
                <fmt:parseDate value="${mr.createdAt}" pattern="yyyy-MM-dd'T'HH:mm" var="parsedDate" type="both" />
                <fmt:formatDate pattern="dd/MM/yyyy" value="${parsedDate}" />
            </td>
            <td><strong>${mr.petName}</strong></td>
            <td>${mr.doctorName}</td>
            <td><div style="max-width:200px;text-overflow:ellipsis;overflow:hidden;white-space:nowrap;" title="${mr.diagnosis}">${mr.diagnosis}</div></td>
            <td>
                <c:choose>
                    <c:when test="${not empty mr.followUpDate}"><span class="badge badge-warning">${mr.followUpDate}</span></c:when>
                    <c:otherwise><span class="text-mute">—</span></c:otherwise>
                </c:choose>
            </td>
            <td>
                <a href="${pageContext.request.contextPath}/customer/medical-records?id=${mr.id}" class="btn btn-outline btn-sm">Xem chi tiết</a>
            </td>
        </tr>
        </c:forEach>
        </tbody>
    </table></div>
    </c:when>
    <c:otherwise>
        <div class="empty-state" style="padding:40px;">
            <span class="empty-icon">🏥</span>
            <p>Tuyệt vời! Thú cưng của bạn chưa có hồ sơ bệnh án nào.</p>
            <p class="text-mute" style="margin-top:10px;">Để thú cưng luôn khỏe mạnh, hãy thường xuyên đưa các bé đi kiểm tra sức khỏe và tiêm phòng định kỳ nhé.</p>
            <br>
            <a href="${pageContext.request.contextPath}/customer/appointments" class="btn btn-primary">Đặt lịch hẹn mới</a>
        </div>
    </c:otherwise>
    </c:choose>
</div>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
