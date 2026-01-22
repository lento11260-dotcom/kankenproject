<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.PostDAO" %>
<%@ page import="model.PostDTO" %>
<%
    request.setCharacterEncoding("UTF-8");
    
    // 0. 로그인 체크
    String userId = (String) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    
    if (userId == null) {
        response.sendRedirect("login.jsp?next=editPost.jsp");
        return;
    }
    
    // 1. 게시글 ID 파라미터 받기
    String idParam = request.getParameter("id");
    if (idParam == null || idParam.isEmpty()) {
        response.sendRedirect("kanken.jsp?error=invalid");
        return;
    }
    
    int postId = 0;
    try {
        postId = Integer.parseInt(idParam);
    } catch (NumberFormatException e) {
        response.sendRedirect("kanken.jsp?error=invalid");
        return;
    }
    
    // 2. DB에서 게시글 가져오기
    PostDAO postDAO = new PostDAO();
    PostDTO post = postDAO.getPostById(postId);
    
    if (post == null) {
        response.sendRedirect("kanken.jsp?error=notfound");
        return;
    }
    
    // 3. 본인 게시글인지 확인
    if (!userId.equals(post.getUserId())) {
        response.sendRedirect("post.jsp?id=" + postId + "&error=unauthorized");
        return;
    }
    
    // 4. POST 요청인 경우 수정 처리
    if ("POST".equals(request.getMethod())) {
        String title = request.getParameter("title");
        String category = request.getParameter("category");
        String content = request.getParameter("content");
        String tags = request.getParameter("tags");
        
        if (title == null || title.trim().isEmpty() || 
            category == null || category.trim().isEmpty() || 
            content == null || content.trim().isEmpty()) {
            response.sendRedirect("editPost.jsp?id=" + postId + "&error=missing");
            return;
        }
        
        title = title.trim();
        category = category.trim();
        content = content.trim();
        tags = (tags != null) ? tags.trim() : "";
        
        int result = postDAO.updatePost(postId, userId, title, category, content, tags);
        
        if (result > 0) {
            response.sendRedirect("post.jsp?id=" + postId + "&success=updated");
        } else {
            response.sendRedirect("editPost.jsp?id=" + postId + "&error=db");
        }
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>記事を編集 - 漢検ひろば</title>
<link rel="stylesheet" href="css/kanken.css">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@300;400;500&family=Noto+Serif+JP:wght@300;400&display=swap" rel="stylesheet">
</head>
<body>
 
    <header class="header">
    <div class="container">
        <a href="kanken.jsp" style="text-decoration: none; color: inherit;">
            <h1 class="blog-title">漢検ひろば</h1>
            <p class="blog-subtitle">記事を編集</p>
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
                    <h2 class="post-title-detail" style="border-bottom: none; margin-bottom: 10px;">記事を編集</h2>
                    <p style="color: #666; margin-bottom: 30px;">記事の内容を修正できます。</p>
                    
                    <%
                        String error = request.getParameter("error");
                        if (error != null) {
                            String errorMsg = "";
                            if ("missing".equals(error)) {
                                errorMsg = "必須項目が入力されていません。";
                            } else if ("db".equals(error)) {
                                errorMsg = "データベースエラーが発生しました。";
                            }
                            if (!errorMsg.isEmpty()) {
                    %>
                    <div style="background-color: #ffebee; color: #c62828; padding: 15px; border: 1px solid #ef9a9a; border-radius: 5px; margin-bottom: 20px;">
                        <%= errorMsg %>
                    </div>
                    <%
                            }
                        }
                    %>
                    
                    <form action="editPost.jsp?id=<%= postId %>" method="post">
                        
                        <div class="form-group" style="margin-bottom: 20px;">
                            <label for="title" class="form-label" style="display:block; margin-bottom: 8px;">タイトル</label>
                            <input type="text" id="title" name="title" class="form-input" style="width: 100%; padding: 12px;" value="<%= post.getTitle() %>" required>
                        </div>
                        
                        <div class="form-group" style="margin-bottom: 20px;">
                            <label for="category" class="form-label" style="display:block; margin-bottom: 8px;">カテゴリー</label>
                            <select id="category" name="category" class="form-select" style="width: 100%; padding: 12px;" required>
                                <option value="漢検学習" <%= "漢検学習".equals(post.getCategory()) ? "selected" : "" %>>漢検学習</option>
                                <option value="学習法" <%= "学習法".equals(post.getCategory()) ? "selected" : "" %>>学習法</option>
                                <option value="基礎学習" <%= "基礎学習".equals(post.getCategory()) ? "selected" : "" %>>基礎学習</option>
                                <option value="四字熟語" <%= "四字熟語".equals(post.getCategory()) ? "selected" : "" %>>四字熟語</option>
                                <option value="その他" <%= "その他".equals(post.getCategory()) ? "selected" : "" %>>その他</option>
                            </select>
                        </div>

                        <div class="form-group" style="margin-bottom: 30px;">
                            <label for="content" class="form-label" style="display:block; margin-bottom: 8px;">本文</label>
                            <textarea id="content" name="content" class="form-textarea" rows="15" style="width: 100%; padding: 12px;" required><%= post.getContent() %></textarea>
                        </div>

                        <div class="form-group" style="margin-bottom: 30px;">
                            <label for="tags" class="form-label" style="display:block; margin-bottom: 8px;">タグ (カンマ区切り)</label>
                            <input type="text" id="tags" name="tags" class="form-input" style="width: 100%; padding: 12px;" value="<%= post.getTags() != null ? post.getTags() : "" %>" placeholder="例：#漢字, #復習, #2級">
                        </div>

                        <div class="form-actions" style="text-align: right;">
                            <a href="post.jsp?id=<%= postId %>" class="reset-btn" style="text-decoration: none; display: inline-block; padding: 12px 25px; margin-right: 10px; cursor: pointer; background: white;">キャンセル</a>
                            <button type="submit" class="submit-btn" style="padding: 12px 40px;">更新する</button>
                        </div>
                    </form>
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

