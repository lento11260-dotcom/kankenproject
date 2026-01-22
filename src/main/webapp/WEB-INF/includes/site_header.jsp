<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String contextPath = request.getContextPath();
%>
<header class="header">
    <div class="container">
        <a href="<%= contextPath %>/kanken.jsp" style="text-decoration: none; color: inherit;">
            <h1 class="blog-title">漢検ひろば</h1>
            <p class="blog-subtitle">一文字一文字、着実に</p>
        </a>
        <div style="float:right; margin-top:10px;">
            <a href="<%= contextPath %>/kanken.jsp" class="auth-btn" style="color:#fff; margin-right:8px;">サイトへ戻る</a>
            <a href="<%= contextPath %>/logout_process.jsp" class="auth-btn" style="color:#fff;">ログアウト</a>
        </div>
    </div>
</header>

<nav class="navigation">
    <div class="container">
        <div class="nav-wrapper">
           <ul class="nav-menu">
                <li><a href="<%= contextPath %>/kanken.jsp" class="nav-link">ホーム</a></li>
                <li><a href="<%= contextPath %>/profile.jsp" class="nav-link">プロフィール</a></li>
                <li><a href="<%= contextPath %>/write.jsp" class="nav-link">記事を書く</a></li>
                <li><a href="<%= contextPath %>/contact.jsp" class="nav-link">お問い合わせ</a></li>
           </ul>
        </div>
    </div>
</nav>
<!-- Admin UI script and modal/toast root (loaded once) -->
<script src="<%= contextPath %>/js/admin-ui.js"></script>