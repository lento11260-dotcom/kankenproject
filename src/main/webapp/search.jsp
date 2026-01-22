<%@page import="model.PostDTO"%>
<%@page import="model.PostDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    // --- 1. 검색어 및 데이터 준비 ---
    request.setCharacterEncoding("UTF-8");
    String query = request.getParameter("query");
    if (query == null) query = "";

    // --- 2. DB에서 검색 실행 ---
    List<PostDTO> searchResults = new ArrayList<>();
    PostDAO postDAO = new PostDAO();
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy年MM月dd日");
    
    if (!query.isEmpty() && !query.trim().isEmpty()) {
        searchResults = postDAO.searchPosts(query.trim());
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>「<%= query %>」の検索結果</title>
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
    String userId = (String) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    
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
            <div class="content-wrapper">
                <section class="blog-posts" style="width: 100%;">
                    <h2 style="margin-bottom: 20px;">
                        「<%= query.isEmpty() ? "全件" : query %>」の検索結果
                        <span style="font-size: 0.9em; color: #666; font-weight: normal;">(<%= searchResults.size() %> 件)</span>
                    </h2>
                    
                    <% if (searchResults.isEmpty() && !query.isEmpty()) { %>
                        <div style="text-align: center; padding: 50px; background: #f9f9f9; border-radius: 8px;">
                            <p style="color: #888;">該当する記事が見つかりませんでした。</p>
                            <p style="color: #888; font-size: 0.9em;">別のキーワードでお試しください。</p>
                        </div>
                    <% } else { %>
                        <% for (PostDTO post : searchResults) { %>
                            <article class="blog-post">
                                <div class="post-header">
                                    <h2 class="post-title"><%= post.getTitle() %></h2>
                                    <div class="post-meta">
                                        <span class="post-date">📅 <%= sdf.format(post.getRegDate()) %></span>
                                        <span class="post-category">📚 <%= post.getCategory() %></span>
                                        <span class="post-views" style="font-size: 0.8rem; color: #888; margin-left: 10px;">👁 <%= post.getViewCount() %></span>
                                    </div>
                                </div>
                                <div class="post-content">
                                    <% 
                                        // 내용이 길면 잘라서 보여줌
                                        String snippet = post.getContent();
                                        if (snippet != null) {
                                            snippet = snippet.replaceAll("<[^>]*>", ""); // HTML 태그 제거
                                            if (snippet.length() > 100) {
                                                snippet = snippet.substring(0, 100) + "....";
                                            }
                                        } else {
                                            snippet = "";
                                        }
                                    %>
                                    <p><%= snippet %></p>
                                </div>
                                <div class="post-footer">
                                    <a href="post.jsp?id=<%= post.getPostId() %>" class="read-more">続きを読む →</a>
                                </div>
                            </article>
                        <% } %>
                    <% } %>
                </section>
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