<%@page import="java.util.Map"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    Map stats = (Map) request.getAttribute("stats");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理者 - 統計</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
</head>
<body>
    <h1>統計</h1>
    <% if (stats != null) { %>
        <ul>
        <% for (Object k : stats.keySet()) { %>
            <li><%= k %>: <%= stats.get(k) %></li>
        <% } %>
        </ul>
    <% } else { %>
        <p>統計データがありません。</p>
    <% } %>
    <p><a href="<%= request.getContextPath() %>/admin/dashboard">ダッシュボードに戻る</a></p>
</body>
</html>