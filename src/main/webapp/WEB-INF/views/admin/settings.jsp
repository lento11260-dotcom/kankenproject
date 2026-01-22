<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理 - 設定</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
</head>
<body>
    <%@ include file="/WEB-INF/includes/site_header.jsp" %>

    <div style="max-width:900px; margin:18px auto;">
        <h1>サイト設定</h1>
        <p class="subtle">ここでサイト全体の設定を更新できます（プレースホルダー）。</p>
        <form method="post" action="<%= request.getContextPath() %>/admin/save-settings">
            <div style="margin:8px 0;"><label>サイト名: <input type="text" name="siteName" value="My Site"></label></div>
            <div style="margin:8px 0;"><label>管理メール: <input type="email" name="adminEmail" value="admin@example.com"></label></div>
            <div style="margin-top:12px;"><button class="btn">保存</button></div>
        </form>
    </div>
</body>
</html>