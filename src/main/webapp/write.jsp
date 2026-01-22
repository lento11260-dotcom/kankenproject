<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% String userId = (String) session.getAttribute("userId"); String userName = (String) session.getAttribute("userName"); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>記事を書く - 漢検ひろば</title>
<link rel="stylesheet" href="css/kanken.css">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@300;400;500&family=Noto+Serif+JP:wght@300;400&display=swap" rel="stylesheet">
</head>
<body>
 
    <header class="header">
    <div class="container">
        <a href="kanken.jsp" style="text-decoration: none; color: inherit;">
            <h1 class="blog-title">漢検ひろば</h1>
            <p class="blog-subtitle">一文字一文字、着実に</p>
        </a>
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
    <% if (userId != null) { %>
        <li><a href="mypage.jsp" class="nav-link">マイページ</a></li>
    <% } %>
</ul>
                
                <div style="display: flex; align-items: center;">
                    <div class="search-box" style="margin-right: 20px;">
                        <form action="search.jsp" method="get">
                            <input type="text" name="query" placeholder="検索..." class="search-input">
                            <button type="submit" class="search-btn">🔍</button>
                        </form>
                    </div>

                    <div class="auth-buttons">
<%
    // 세션에서 userId와 userName을 가져옵니다.
    
    // userId가 null이 아니면 (즉, 로그인 되어 있으면)
    if (userId != null) {
%>
        <span style="font-size: 0.9rem; margin-right: 5px; color: #555;"><%= userName %>様</span>
        <a href="logout_process.jsp" class="auth-btn logout">ログアウト</a>
<%
    } else {
%>
        <a href="login.jsp" class="auth-btn login">ログイン</a>
        <a href="register.jsp" class="auth-btn register">会員登録</a>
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
            <div class="post-detail">
                <div class="blog-post-detail">
                    <h2 class="post-title-detail" style="border-bottom: none; margin-bottom: 10px;">新しい記事を書く</h2>
                    <p style="color: #666; margin-bottom: 30px;">学習の記録を残しましょう。</p>
                    
                    <%
                        // 로그인 체크
                        if (userId == null) {
                    %>
                    <div style="background-color: #fff3cd; color: #856404; padding: 20px; border: 1px solid #ffeaa7; border-radius: 5px; text-align: center;">
                        <p style="margin-bottom: 15px;">記事を投稿するには<a href="login.jsp" style="color: #3b5998; font-weight: bold; margin: 0 5px;">ログイン</a>が必要です。</p>
                        <a href="login.jsp" class="submit-btn" style="text-decoration: none; display: inline-block;">ログインページへ</a>
                    </div>
                    <%
                        } else {
                    %>
                    <form action="write-action.jsp" method="post">
                        
                        <div class="form-group" style="margin-bottom: 20px;">
                            <label for="title" class="form-label" style="display:block; margin-bottom: 8px;">タイトル</label>
                            <input type="text" id="title" name="title" class="form-input" style="width: 100%; padding: 12px;" placeholder="例：今日の漢字学習" required>
                        </div>
                        
                        <div class="form-group" style="margin-bottom: 20px;">
                            <label for="category" class="form-label" style="display:block; margin-bottom: 8px;">カテゴリー</label>
                            <select id="category" name="category" class="form-select" style="width: 100%; padding: 12px;" required>
                                <option value="漢検学習">漢検学習</option>
                                <option value="学習法">学習法</option>
                                <option value="基礎学習">基礎学習</option>
                                <option value="四字熟語">四字熟語</option>
                                <option value="その他">その他</option>
                            </select>
                        </div>

                        <div class="form-group" style="margin-bottom: 30px;">
                            <label for="content" class="form-label" style="display:block; margin-bottom: 8px;">本文</label>
                            <textarea id="content" name="content" class="form-textarea" rows="15" style="width: 100%; padding: 12px;" placeholder="ここに内容を書いてください..." required></textarea>
                        </div>

                        <div class="form-group" style="margin-bottom: 30px;">
                            <label for="tags" class="form-label" style="display:block; margin-bottom: 8px;">タグ (カンマ区切り)</label>
                            <input type="text" id="tags" name="tags" class="form-input" style="width: 100%; padding: 12px;" placeholder="例：#漢字, #復習, #2級">
                        </div>

                        <div class="form-actions" style="text-align: right;">
                            <button type="button" onclick="history.back()" class="reset-btn" style="padding: 12px 25px; margin-right: 10px; cursor: pointer; background: white;">キャンセル</button>
                            <button type="submit" class="submit-btn" style="padding: 12px 40px;">投稿する</button>
                        </div>
                    </form>
                    <%
                        }
                    %>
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
                        <li><a href="kanken.jsp">ホーム</a></li>
                        <li><a href="profile.jsp">筆者プロフィール</a></li>
                        <li><a href="contact.jsp">お問い合わせ</a></li>
                        <li><a href="sitemap.jsp">サイトマップ</a></li>
                    </ul>
                </div>
                
                <div class="footer-section">
                    <h4>プライバシー/管理</h4>
                    <ul>
                        <li><a href="privacy.jsp">プライバシーポリシー</a></li>
                        <li><a href="terms.jsp">利用規約</a></li>
                        <li><a href="login.jsp">ログイン/登録</a></li>
                        <li><a href="admin.jsp">管理者ページ</a></li>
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