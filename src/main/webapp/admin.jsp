<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // 관리자 권한 확인
    String userId = (String) session.getAttribute("userId");
    String isAdmin = (String) session.getAttribute("isAdmin");
    String contextPath = request.getContextPath();
    
    if (userId == null || !"Y".equals(isAdmin)) {
        // Forward to friendly page instead of redirecting to login
        request.getRequestDispatcher("/WEB-INF/views/error/no_privileges.jsp").forward(request, response);
        return;
    }

    // 管理者の場合はクライアント側でダッシュボードへリダイレクトします（HTMLフォールバックを表示するため）
    String dashboardUrl = contextPath + "/admin/dashboard";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理者ダッシュボードへ移動します...</title>
    <script>
        // 即時リダイレクト（JS）。JSが無効な場合は手動リンクで移動できます。
        window.location.href = '<%= dashboardUrl %>';
    </script>
    <noscript>
        <meta http-equiv="refresh" content="0;url=<%= dashboardUrl %>">
    </noscript>
</head>
<body>
    <p>管理ダッシュボードへ移動します。自動的に移動しない場合は、<a href="<%= dashboardUrl %>">こちらをクリック</a>してください。</p>
</body>
</html>