<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>会員登録 - 漢検ひろば</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@300;400;500&family=Noto+Serif+JP:wght@300;400&display=swap" rel="stylesheet">
<style>
/* ログイン/登録ページ専用のスタイルを一時的に追加 */
.auth-container {
    max-width: 400px;
    margin: 60px auto;
    padding: 40px;
    background: white;
    border: 1px solid #ddd;
    border-radius: 8px;
    box-shadow: 0 4px 8px rgba(0, 0, 0, 0.05);
}

.auth-container h2 {
    text-align: center;
    margin-bottom: 30px;
    color: var(--primary-color);
    border-bottom: 2px solid var(--accent-color);
    display: inline-block;
}

.form-group {
    margin-bottom: 20px;
}

.form-group label {
    display: block;
    margin-bottom: 8px;
    font-weight: 500;
    color: #333;
}

.form-input {
    width: 100%;
    padding: 12px;
    border: 1px solid #ccc;
    border-radius: 4px;
    box-sizing: border-box; 
}

.form-btn {
    width: 100%;
    padding: 12px;
    background-color: var(--accent-color); /* 登録ボタンはアクセントカラーを使用 */
    color: white;
    border: none;
    border-radius: 4px;
    font-size: 1rem;
    cursor: pointer;
    transition: background-color 0.3s;
}

.form-btn:hover {
    background-color: #f7b731; /* アクセントカラーの濃い色 */
}

.link-text {
    text-align: center;
    margin-top: 20px;
    font-size: 0.9rem;
}

.link-text a {
    color: var(--primary-color);
    text-decoration: none;
    font-weight: 500;
}
</style>
</head>
<body>
    <header class="header">
        <div class="container">
            <a href="${pageContext.request.contextPath}/post/list" style="text-decoration: none; color: inherit;">
                <h1 class="blog-title">漢検ひろば</h1>
                <p class="blog-subtitle">一文字一文字,着実に</p>
            </a>
        </div>
    </header>

    <nav class="navigation">
        <div class="container">
            <div class="nav-wrapper">
               <ul class="nav-menu">
    <li><a href="${pageContext.request.contextPath}/post/list" class="nav-link">ホーム</a></li>
    <li><a href="${pageContext.request.contextPath}/member/profile" class="nav-link">プロフィール</a></li>
    <li><a href="${pageContext.request.contextPath}/post/write" class="nav-link">記事を書く</a></li>
    <li><a href="${pageContext.request.contextPath}/contact" class="nav-link">お問い合わせ</a></li>
</ul>
                
                <div style="display: flex; align-items: center;">
                    <div class="search-box" style="margin-right: 20px;">
                        <form action="${pageContext.request.contextPath}/post/search" method="get">
                            <input type="text" name="query" placeholder="検索..." class="search-input">
                            <button type="submit" class="search-btn">🔍</button>
                        </form>
                    </div>

                    <div class="auth-buttons">
<%
    String userId_auth = (String) session.getAttribute("userId");
    String userName_auth = (String) session.getAttribute("userName");
    
    if (userId_auth != null) {
%>
        <span style="font-size: 0.9rem; margin-right: 5px; color: #555;"><%= userName_auth %>様</span>
        <a href="${pageContext.request.contextPath}/member/logout" class="auth-btn logout">ログアウト</a>
<%
    } else {
%>
        <a href="${pageContext.request.contextPath}/member/login" class="auth-btn login">ログイン</a>
        <a href="${pageContext.request.contextPath}/member/register" class="auth-btn register">会員登録</a>
<%
    }
%>
</div>
                </div>
            </div>
        </div>
    </nav>

    <main class="main-content">
        <div class="container">
            <div class="auth-container">
                <h2>新規会員登録</h2>
                
                <form action="${pageContext.request.contextPath}/member/register" method="post"> 
                    <div class="form-group">
                        <label for="new_user_id">ユーザーID (必須)</label>
                        <input type="text" id="new_user_id" name="new_user_id" class="form-input" required>
                    </div>
                    <div class="form-group">
                        <label for="email">メールアドレス (必須)</label>
                        <input type="email" id="email" name="email" class="form-input" required>
                    </div>
                    <div class="form-group">
                        <label for="new_password">パスワード (必須)</label>
                        <input type="password" id="new_password" name="new_password" class="form-input" required>
                    </div>
                    <div class="form-group">
                        <label for="confirm_password">パスワード確認</label>
                        <input type="password" id="confirm_password" name="confirm_password" class="form-input" required>
                    </div>
                    <button type="submit" class="form-btn">登録을 완료하기</button>
                </form>

                <div class="link-text">
                    アカウントをお持ちですか？ <a href="${pageContext.request.contextPath}/member/login">ログインはこちら</a>
                </div>
            </div>
        </div>
    </main>

   <footer class="footer">
        <div class="container">
            
            <div class="footer-content-wrapper">
                
                <div class="footer-section">
                    <h4>📚 漢検ひろばについて</h4>
                    <p>
                        漢検合格を目指す全ての方に向けた、日々の学習記録と情報共有のためのブログです。一緒に一文字ずつ、着実に目標を達成しましょう。
                    </p>
                </div>
                
                <div class="footer-section">
                    <h4>クイックリンク</h4>
                    <ul>
                        <li><a href="${pageContext.request.contextPath}/post/list">ホーム</a></li>
                        <li><a href="${pageContext.request.contextPath}/member/profile">筆者プロフィール</a></li>
                        <li><a href="${pageContext.request.contextPath}/contact">お問い合わせ</a></li>
                        <li><a href="${pageContext.request.contextPath}/sitemap.jsp">サイトマップ</a></li>
                    </ul>
                </div>
                
                <div class="footer-section">
                    <h4>プライバシー/管理</h4>
                    <ul>
                        <li><a href="${pageContext.request.contextPath}/privacy.jsp">プライバシーポリシー</a></li>
                        <li><a href="${pageContext.request.contextPath}/terms.jsp">利用規約</a></li>
                        <li><a href="${pageContext.request.contextPath}/member/login">ログイン/登録</a></li>
                        <li><a href="${pageContext.request.contextPath}/admin/dashboard">管理者ページ</a></li>
                    </ul>
                </div>
                
            </div>
            
            <div class="copyright">
                <p>© 2026 漢検ひろば - すべての権利を保有</p>
            </div>
        </div>
    </footer>
</body>
</html>