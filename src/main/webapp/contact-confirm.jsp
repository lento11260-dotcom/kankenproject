<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");
    String name = request.getParameter("name");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>送信完了 - 漢検ひろば</title>
<link rel="stylesheet" href="css/kanken.css">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@300;400;500&family=Noto+Serif+JP:wght@300;400&display=swap" rel="stylesheet">
</head>
<body>
    <header class="header">
        <div class="container">
            <h1 class="blog-title">漢検ひろば</h1>
        </div>
    </header>

    <nav class="navigation">
        <div class="container">
            <div class="nav-wrapper">
              <ul class="nav-menu">
    <li><a href="kanken.jsp" class="nav-link">ホーム</a></li>
    <li><a href="profile.jsp" class="nav-link">プロフィール</a></li>
    <li><a href="write.jsp" class="nav-link">記事を書く</a></li>
    <li><a href="contact.jsp" class="nav-link">お問い合わせ</a></li>
</ul>
                
            </div>
        </div>
    </nav>

    <main class="main-content">
        <div class="container">
            <div class="blog-post-detail confirm-container">
                <div class="success-icon">📬</div>
                <h2 class="post-title-detail" style="border:none; text-align: center;">送信が完了しました</h2>
                
                <p style="font-size: 1.1rem; margin: 20px 0;">
                    <strong><%= name != null ? name : "ゲスト" %></strong> 様、お問い合わせありがとうございます。<br>
                    内容を確認の上、通常2〜3営業日以内にご返信させていただきます。
                </p>
                
                <div style="margin-top: 40px;">
                    <a href="kanken.jsp" class="submit-btn" style="text-decoration: none; display: inline-block;">ホームに戻る</a>
                </div>
            </div>
        </div>
    </main>

    <footer class="footer">
        <div class="container">
            <p class="footer-text">© 2026 漢検ひろば</p>
        </div>
    </footer>
</body>
</html>