<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="model.VisitDAO" %>
<%@ page import="model.PostDAO" %>
<%@ page import="model.PostDTO" %>
<%@ page import="model.LikeDAO" %>
<%
    // ----------------------------------------------------
    // 1. 방문 통계 처리 로직 (페이지 로드 시 1회 실행)
    // ----------------------------------------------------
    VisitDAO visitDAO = new VisitDAO();	
    // 방문 기록을 DB에 업데이트 (일일 및 누적 카운트 증가)
    // NOTE: 실제 운영 환경에서는 세션을 사용하여 중복 카운트를 방지해야 합니다.
    visitDAO.recordVisit(); 

    // 업데이트된 통계 값을 가져옵니다.
    int dailyVisits = visitDAO.getDailyCount();
    int totalVisits = visitDAO.getTotalCount();
    
    // ----------------------------------------------------
    // 2. DB에서 게시글 데이터 가져오기
    // ----------------------------------------------------
    PostDAO postDAO = new PostDAO();
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy年MM月dd日");
    
    // (B) 필터링 (카테고리)
    String selectedCategory = request.getParameter("category");
    if(selectedCategory == null) selectedCategory = "";
            // 카테고리별 또는 전체 게시글 가져오기
    List<PostDTO> allPosts;
    if(selectedCategory.isEmpty()) {
        allPosts = postDAO.getAllPosts();
    } else {
        allPosts = postDAO.getPostsByCategory(selectedCategory);
    }
        // (A) 카테고리 카운트 (전체 게시글에서 계산)
    Map<String, Integer> categoryCounts = new HashMap<>();
    List<PostDTO> allPostsForCategory = postDAO.getAllPosts();
    for(PostDTO p : allPostsForCategory) {
        String cat = p.getCategory();
        if(cat == null || cat.trim().isEmpty()) cat = "未分類"; // 안전한 기본값
        categoryCounts.put(cat, categoryCounts.getOrDefault(cat, 0) + 1);
    }
        List<PostDTO> filteredPosts = allPosts;
        // (C) 페이지네이션 로직 구현
    int currentPage = 1; // 기본 1페이지
    if(request.getParameter("page") != null) {
        try {
            currentPage = Integer.parseInt(request.getParameter("page"));
        } catch(NumberFormatException e) { currentPage = 1; }
    }
        int itemsPerPage = 5; // 한 페이지당 보여줄 글 개수
    int totalItems = filteredPosts.size();
    int totalPages = (int) Math.ceil((double) totalItems / itemsPerPage);
        // 범위 계산 (IndexOutOfBounds 방지)
    int startIndex = (currentPage - 1) * itemsPerPage;
    int endIndex = Math.min(startIndex + itemsPerPage, totalItems);
        // 현재 페이지에 보여줄 리스트만 자르기
    List<PostDTO> displayPosts = new ArrayList<>();
    if (startIndex < totalItems) {
        displayPosts = filteredPosts.subList(startIndex, endIndex);
    }
        // ----------------------------------------------------
    // 4. 인증 상태 가져오기 (로그인/회원가입 로직에서 사용)
    // ----------------------------------------------------
    String userId = (String) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    // 간단한 HTML 이스케이프 (최소한의 XSS 방지)
    String safeUserName = null;
    if(userName != null) {
        safeUserName = userName.replaceAll("<","&lt;").replaceAll(">","&gt;");
    }

    // Instantiate LikeDAO once to avoid creating it inside the loop for each post (reduces DB calls)
    model.LikeDAO likeDAO = new model.LikeDAO();
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>漢検ひろば</title>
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
        <li><a href="mypage.jsp" class="nav-link" style="font-weight:bold;color:#fff;">マイページ</a></li>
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
    // userId가 null이 아니면 (즉, 로그인 되어 있으면)
    if (userId != null) {
%>
        <span style="font-size: 0.9rem; margin-right: 5px; color: #fff;"><%= (safeUserName != null ? safeUserName : "") %>様</span>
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
        <%
                // ⭐️ 회원 등록 완료 메시지 표시
                String regSuccess = request.getParameter("reg_success");
                String registeredUser = request.getParameter("user");
                String safeRegisteredUser = "";
                if (registeredUser != null) {
                    safeRegisteredUser = registeredUser.replaceAll("<","&lt;").replaceAll(">","&gt;");
                }
                if (regSuccess != null && regSuccess.equals("true")) {
            %>
                    <div style="background-color: #e8f5e9; color: #2e7d32; padding: 15px; border: 1px solid #c8e6c9; border-radius: 5px; text-align: center; margin-bottom: 20px;">
                        <strong><%= safeRegisteredUser %></strong>様、新規会員登録が完了しました！早速ログインしてひろばを始めましょう。
                    </div>
            <%
                }
            %>
            <%
                // 게시글 작성 성공 메시지
                String postSuccess = request.getParameter("success");
                if (postSuccess != null && postSuccess.equals("posted")) {
            %>
                    <div style="background-color: #e8f5e9; color: #2e7d32; padding: 15px; border: 1px solid #c8e6c9; border-radius: 5px; text-align: center; margin-bottom: 20px;">
                        記事が正常に投稿されました！
                    </div>
            <%
                }
            %>
            <div class="content-wrapper">
                <section class="blog-posts">
                    <% if(!selectedCategory.isEmpty()) { %>
                        <div style="margin-bottom: 20px; padding-bottom: 10px; border-bottom: 1px solid #ddd;">
                            <h3 style="color: var(--primary-color);">カテゴリー: <%= selectedCategory %></h3>
                            <a href="kanken.jsp" style="font-size: 0.9rem; color: #666;">(すべて表示)</a>
                        </div>
                    <% } %>

                    <% 
                        if (displayPosts.isEmpty()) { 
                    %>
                        <p style="padding: 50px; text-align: center; color: #888;">記事が見つかりません。</p>
                    <% 
                        } else {
                            for(PostDTO post : displayPosts) { 
                                // 내용 미리보기 (HTML 태그 제거 및 길이 제한)
                                String preview = post.getContent();
                                if (preview != null) {
                                    preview = preview.replaceAll("<[^>]*>", ""); // HTML 태그 제거
                                    if (preview.length() > 150) {
                                        preview = preview.substring(0, 150) + "...";
                                    }
                                } else {
                                    preview = "";
                                }
                    %>
                    <article class="blog-post">
                        <div class="post-header">
                            <h2 class="post-title"><%= post.getTitle() %></h2>
                            <div class="post-meta">
                                <span class="post-date">📅 <%= sdf.format(post.getRegDate()) %></span>
                                <span class="post-category">
                                    <a href="kanken.jsp?category=<%= post.getCategory() %>" style="text-decoration: none; color: inherit;">
                                        📚 <%= post.getCategory() %>
                                    </a>
                                </span>
                                <span class="post-views" style="font-size: 0.8rem; color: #888; margin-left: 10px;">👁 <%= post.getViewCount() %></span>
                                <%                                    int postLikeCount = likeDAO.getPostLikeCount(post.getPostId());                                %>
                                <span class="post-likes" style="font-size: 0.8rem; color: #888; margin-left: 10px;">❤️ <%= postLikeCount %></span>
                            </div>
                        </div>
                        <div class="post-content">
                            <p><%= preview %></p>
                        </div>
                        <div class="post-footer">
                            <a href="post.jsp?id=<%= post.getPostId() %>" class="read-more">続きを読む →</a>
                        </div>
                    </article>
                    <% 
                            } 
                        } 
                    %>

                    <% if(totalPages > 1) { %>
                    <div class="pagination">
                        <% if(currentPage > 1) { %>
                            <a href="kanken.jsp?page=<%= currentPage - 1 %>&category=<%= selectedCategory %>" class="page-link">←</a>
                        <% } %>

                        <% for(int i = 1; i <= totalPages; i++) { %>
                            <a href="kanken.jsp?page=<%= i %>&category=<%= selectedCategory %>" 
                               class="page-link <%= (i == currentPage) ? "active" : "" %>">
                                <%= i %>
                            </a>
                        <% } %>

                        <% if(currentPage < totalPages) { %>
                            <a href="kanken.jsp?page=<%= currentPage + 1 %>&category=<%= selectedCategory %>" class="page-link">→</a>
                        <% } %>
                    </div>
                    <% } %>

                </section>

                <aside class="sidebar">
                    <div class="sidebar-widget">
                        <h3 class="widget-title">プロフィール</h3>
                        <div class="profile">
                            <div class="profile-avatar"></div>
                            <p class="profile-text">漢字学習者</p>
                            <p class="profile-description">漢検2級合格を目指して日々勉強中。漢字の美しさと奥深さに魅了されています。</p>
                        </div>
                    </div>

                    <div class="sidebar-widget">
                        <h3 class="widget-title">カテゴリー</h3>
                        <ul class="category-list">
                            <% for(String catName : categoryCounts.keySet()) { %>
                            <li>
                                <a href="kanken.jsp?category=<%= catName %>">
                                    <%= catName %> (<%= categoryCounts.get(catName) %>)
                                </a>
                            </li>
                            <% } %>
                        </ul>
                    </div>
						<div class="sidebar-widget">
    <h3 class="widget-title">📺 おすすめチャンネル</h3>
    <div class="youtube-recommendations">
        
        <div class="yt-channel-card" style="margin-bottom: 15px; border: 1px solid #eee; border-radius: 10px; padding: 12px; transition: transform 0.3s ease; background: #fafafa;">
            <a href="https://www.youtube.com/@abikanji" target="_blank" style="text-decoration: none; color: inherit; display: flex; align-items: center;">
                <div style="background: #FF0000; color: white; width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin-right: 12px; font-weight: bold;">あ</div>
                <div>
                    <strong style="display: block; font-size: 0.95rem; color: #333;">あび漢字 (abikanji)</strong>
                    <span style="font-size: 0.8rem; color: #e62117;">▶ 詳しく見る</span>
                </div>
            </a>
        </div>

        <div class="yt-channel-card" style="border: 1px solid #eee; border-radius: 10px; padding: 12px; transition: transform 0.3s ease; background: #fafafa;">
            <a href="https://www.youtube.com/@きくりん漢字ソムリエ" target="_blank" style="text-decoration: none; color: inherit; display: flex; align-items: center;">
                <div style="background: #333; color: white; width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin-right: 12px; font-weight: bold;">き</div>
                <div>
                    <strong style="display: block; font-size: 0.95rem; color: #333;">きくりん漢字ソムリエ</strong>
                    <span style="font-size: 0.8rem; color: #e62117;">▶ 詳しく見る</span>
                </div>
            </a>
        </div>

    </div>
</div>

<style>
    /* 마우스 올렸을 때 효과 */
    .yt-channel-card:hover {
        transform: translateY(-3px);
        box-shadow: 0 4px 10px rgba(0,0,0,0.1);
        border-color: #FF0000 !important;
    }
    .yt-channel-card strong {
        transition: color 0.3s;
    }
    .yt-channel-card:hover strong {
        color: #e62117;
    }
</style>
                    <div class="sidebar-widget">
                        <h3 class="widget-title">最近の記事</h3>
                        <ul class="recent-posts">
                            <%                                 // 최신순 5개 (페이지네이션과 상관없이 항상 최신글 보여줌)                                // 재사용 가능한 'allPostsForCategory' 를 사용하여 추가 DB 호출을 피함                                List<PostDTO> recentPosts = allPostsForCategory;                                int limit = Math.min(recentPosts.size(), 5);                                for(int i = 0; i < limit; i++) {                                    PostDTO p = recentPosts.get(i);                            %>
                            <li>
                                <a href="post.jsp?id=<%= p.getPostId() %>"><%= p.getTitle() %></a>
                            </li>
                            <% } %>
                        </ul>
                    </div>
                    
                    <!-- ⭐️⭐️⭐️ 업데이트된 액세스 통계 섹션 ⭐️⭐️⭐️ -->
                    <div class="sidebar-widget">
                        <h3 class="widget-title">📈 アクセス統計</h3>
                        <div class="visitor-stats">
                            
                            <p style="font-size: 0.9rem; color: var(--text-color); font-weight: 500;">
                                漢検学習仲間、今日もお疲れ様です！
                            </p>

                            <div class="stat-group">
                                <div class="stat-item-visitor">
                                    <span class="stat-number-visitor">
                                        <span id="today-visitors"><%= dailyVisits %></span>
                                    </span>
                                    <span class="stat-label-visitor">今日の訪問者 (Today)</span>
                                </div>

                                <div class="stat-item-visitor">
                                    <span class="stat-number-visitor">
                                        <span id="total-visitors"><%= totalVisits %></span>
                                    </span>
                                    <span class="stat-label-visitor">累計訪問者 (Total)</span>
                                </div>
                            </div>
                        </div>
                    </div>
                    <!-- ⭐️⭐️⭐️ ⭐️⭐️⭐️ -->
                </aside>
            </div>
        </div>
    </main>

    <div class="bottom-banner">
        </div>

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