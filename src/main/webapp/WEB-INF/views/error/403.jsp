<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="/WEB-INF/views/common/header.jsp" %>
<div style="max-width:600px;margin:60px auto;padding:0 24px;text-align:center;">
    <div style="font-size:80px;margin-bottom:16px;">🚫</div>
    <h1 style="font-size:32px;font-weight:800;margin-bottom:8px;">Không có quyền truy cập</h1>
    <p style="color:var(--text-mute);margin-bottom:24px;">Bạn không có quyền truy cập trang này.</p>
    <a href="${pageContext.request.contextPath}/" class="btn btn-primary">← Về trang chủ</a>
</div>
<%@ include file="/WEB-INF/views/common/footer.jsp" %>
