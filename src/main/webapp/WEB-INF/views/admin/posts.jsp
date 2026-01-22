<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    // 임시 플레이스홀더 뷰: 실제 구현 시 PostDAO에서 전달된 postList를 출력하도록 확장하세요.
    List postList = (List) request.getAttribute("postList");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理者 - 投稿管理</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
</head>
<body>
    <%@ include file="/WEB-INF/includes/site_header.jsp" %>

    <h1>投稿管理</h1>
    <% if (postList != null && !postList.isEmpty()) { %>
        <table class="admin-table" border="0" cellpadding="6" cellspacing="0">
            <thead>
                <tr><th>ID</th><th>タイトル</th><th>作成者</th><th>カテゴリ</th><th>日時</th><th>操作</th></tr>
            </thead>
            <tbody>
                <% for (Object p : postList) { model.PostDTO pd = (model.PostDTO) p; %>
                <tr>
                    <td><%= pd.getPostId() %></td>
                    <td><a href="<%= request.getContextPath() %>/post.jsp?id=<%= pd.getPostId() %>"><%= pd.getTitle() %></a></td>
                    <td><%= pd.getUserName() %></td>
                    <td><%= pd.getCategory() %></td>
                    <td><%= pd.getRegDate() %></td>
                    <td><button class="btn-admin danger small" onclick="deletePost(<%= pd.getPostId() %>)">削除</button></td>
                </tr>
                <% } %>
            </tbody>
        </table>
    <% } else { %>
        <p>投稿が見つかりません。</p>
    <% } %>
    <p><a href="<%= request.getContextPath() %>/admin/dashboard">ダッシュボードに戻る</a></p>

    <script>
        function deletePost(postId) {
            window.adminUI.showConfirm('投稿を削除', '本当にこの投稿を削除しますか？', function(confirmed){
                if (!confirmed) return;
                window.adminUI.deletePost('<%= request.getContextPath() %>', postId, function(success){
                    if (success) {
                        setTimeout(function(){ location.reload(); }, 600);
                    }
                });
            });
        }
    </script>
</body>
</html>