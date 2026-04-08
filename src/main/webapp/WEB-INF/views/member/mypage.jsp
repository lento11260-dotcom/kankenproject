<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%@ page import="model.MemberDAO" %>
<%@ page import="model.MemberDTO" %>
<%
    String userId = (String) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    MemberDAO memberDAO = new MemberDAO();
    MemberDTO member = memberDAO.getMemberById(userId);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>マイページ - プロフィール管理</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
    <style>
        .mypage-container { max-width: 700px; margin: 40px auto; background: #fff; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); padding: 40px; }
        .profile-img { width: 120px; height: 120px; border-radius: 50%; object-fit: cover; border: 3px solid #eee; }
        .profile-form { margin-top: 30px; }
        .profile-form input, .profile-form textarea { width: 100%; margin-bottom: 15px; padding: 10px; border-radius: 5px; border: 1px solid #ccc; }
        .profile-form button { padding: 10px 24px; background: var(--primary-color); color: #fff; border: none; border-radius: 5px; font-weight: 600; cursor: pointer; }
        .profile-form button:hover { background: #1a3c25; }
        /* 네비게이션 메뉴 스타일 */
        .navigation { background: #f8f8f8; padding: 10px 0; }
        .nav-wrapper { display: flex; justify-content: space-between; align-items: center; max-width: 1200px; margin: 0 auto; }
        .nav-menu { list-style: none; padding: 0; margin: 0; display: flex; }
        .nav-menu li { margin-right: 20px; }
        .nav-link { text-decoration: none; color: #333; font-weight: 500; }
        .nav-link:hover { text-decoration: underline; }
        .auth-buttons { display: flex; align-items: center; }
        .auth-btn { text-decoration: none; padding: 8px 16px; border-radius: 5px; margin-left: 10px; }
        .login { background: #007bff; color: #fff; }
        .login:hover { background: #0056b3; }
        .register { background: #28a745; color: #fff; }
        .register:hover { background: #218838; }
        .logout { background: #dc3545; color: #fff; }
        .logout:hover { background: #c82333; }
    </style>
</head>
<body>
    <%-- 네비게이션 메뉴 추가 --%>
    <nav class="navigation">
        <div class="container">
            <div class="nav-wrapper">
                <ul class="nav-menu">
                    <li><a href="${pageContext.request.contextPath}/" class="nav-link">ホーム</a></li>
                    <li><a href="profile.jsp" class="nav-link">プロフィール</a></li>
                    <li><a href="write.jsp" class="nav-link">記事を書く</a></li>
                    <li><a href="contact.jsp" class="nav-link">お問い合わせ</a></li>
                    <% if (userId != null) { %>
                    <li><a href="mypage.jsp" class="nav-link" style="font-weight:bold;color:#2563eb;">マイページ</a></li>
                    <% } %>
                </ul>
                <div style="display: flex; align-items: center;">
                    <div class="auth-buttons">
                        <% if (userId != null) { %>
                            <span style="font-size: 0.9rem; margin-right: 5px; color: #555;">ようこそ, <%= userId %>様</span>
                            <a href="logout_process.jsp" class="auth-btn logout">ログアウト</a>
                        <% } else { %>
                            <a href="login.jsp" class="auth-btn login">ログイン</a>
                            <a href="register.jsp" class="auth-btn register">会員登録</a>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>
    </nav>
    <div class="mypage-container">
        <h2>マイページ</h2>
        <a href="notifications.jsp" style="float:right; margin-bottom:10px; font-size:1rem; color:#2563eb; text-decoration:underline;">🔔 お知らせ確認</a>
        <% 
            String profileUpdateMsg = (String) session.getAttribute("profileUpdateMsg");
            if (profileUpdateMsg != null) {
        %>
        <div style="background:#e3fcec; color:#2563eb; border:1px solid #b2f5ea; padding:12px 18px; border-radius:6px; margin-bottom:18px; font-weight:600;">
            <%= profileUpdateMsg %>
        </div>
        <% 
                session.removeAttribute("profileUpdateMsg");
            }
            String profileUpdateError = (String) session.getAttribute("profileUpdateError");
            if (profileUpdateError != null) {
        %>
        <div style="background:#ffecec; color:#d32f2f; border:1px solid #f5b2b2; padding:12px 18px; border-radius:6px; margin-bottom:18px; font-weight:600;">
            <%= profileUpdateError %>
        </div>
        <% 
                session.removeAttribute("profileUpdateError");
            }
        %>
        <form class="profile-form" action="${pageContext.request.contextPath}/member/updateProfile" method="post" enctype="multipart/form-data">
            <img src="<%= (member != null && member.getProfileImgPath() != null) ? member.getProfileImgPath() : "images/default_profile.png" %>" class="profile-img" id="profilePreview">
            <input type="file" name="profileImg" accept="image/*" onchange="previewImg(event)">
            <input type="text" name="nickname" value="<%= (member != null && member.getNickname() != null) ? member.getNickname() : "" %>" placeholder="ニックネーム">
            <textarea name="bio" rows="3" placeholder="自己紹介"><%= (member != null && member.getBio() != null) ? member.getBio() : "" %></textarea>
            <button type="submit">プロフィール更新</button>
        </form>
        <script>
        function previewImg(e) {
            const reader = new FileReader();
            reader.onload = function(ev) {
                document.getElementById('profilePreview').src = ev.target.result;
            };
            reader.readAsDataURL(e.target.files[0]);
        }
        </script>
    </div>
</body>
</html>