<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div class="layout"><div class="main-content">

<div class="page-header">
    <div><div class="page-title">🔔 Thông báo</div></div>
    <form method="post" action="${pageContext.request.contextPath}/notifications" style="display:inline;">
        <input type="hidden" name="action" value="markAll">
        <button type="submit" class="btn btn-secondary btn-sm">✓ Đánh dấu đã đọc tất cả</button>
    </form>
</div>

<div class="card" style="padding:0;">
<c:forEach var="n" items="${notifications}">
<c:choose>
<c:when test="${!n.read}">
<div style="display:flex;gap:16px;padding:16px 20px;border-bottom:1px solid var(--border);background:var(--primary-light);">
    <div style="font-size:24px;flex-shrink:0;">${n.typeIcon}</div>
    <div style="flex:1;">
        <div style="font-weight:700;">${n.title}</div>
        <div class="text-mute" style="font-size:13px;margin-top:4px;">${n.message}</div>
        <div class="text-mute" style="font-size:11px;margin-top:4px;">${n.createdAt}</div>
    </div>
</c:when>
<c:otherwise>
<div style="display:flex;gap:16px;padding:16px 20px;border-bottom:1px solid var(--border);">
    <div style="font-size:24px;flex-shrink:0;">${n.typeIcon}</div>
    <div style="flex:1;">
        <div style="font-weight:500;">${n.title}</div>
        <div class="text-mute" style="font-size:13px;margin-top:4px;">${n.message}</div>
        <div class="text-mute" style="font-size:11px;margin-top:4px;">${n.createdAt}</div>
    </div>
</c:otherwise>
</c:choose>
    <c:if test="${!n.read}">
    <form method="post" action="${pageContext.request.contextPath}/notifications">
        <input type="hidden" name="action" value="markRead"><input type="hidden" name="id" value="${n.id}">
        <button type="submit" class="btn btn-secondary btn-sm">✓</button>
    </form>
    </c:if>
</div>
</c:forEach>
<c:if test="${empty notifications}">
<div class="empty-state"><span class="empty-icon">🔔</span><h3>Không có thông báo nào</h3></div>
</c:if>
</div>

</div></div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
