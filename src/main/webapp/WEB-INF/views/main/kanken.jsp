<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>漢検ひろば</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@300;400;500&family=Noto+Serif+JP:wght@300;400&display=swap" rel="stylesheet">
</head>
<body>
    <header class="header">
        <div class="container">
            <a href="${pageContext.request.contextPath}/" style="text-decoration: none; color: inherit;">
                <h1 class="blog-title">漢検ひろば</h1>
                <p class="blog-subtitle">一文字一文字、着実に</p>
            </a>
        </div>
    </header>

    <nav class="navigation">
        <div class="container">
            <div class="nav-wrapper">
               <ul class="nav-menu">
                    <li><a href="${pageContext.request.contextPath}/" class="nav-link">ホーム</a></li>
                    <li><a href="${pageContext.request.contextPath}/member/profile" class="nav-link">プロフィール</a></li>
                    <li><a href="${pageContext.request.contextPath}/post/write" class="nav-link">記事を書く</a></li>
                    <li><a href="${pageContext.request.contextPath}/contact" class="nav-link">お問い合わせ</a></li>
                    <c:if test="${not empty sessionScope.userId}">
                        <li><a href="${pageContext.request.contextPath}/member/mypage" class="nav-link" style="font-weight:bold;color:#fff;">マイページ</a></li>
                    </c:if>
                </ul>
                
                <div style="display: flex; align-items: center;">
                    <div class="search-box" style="margin-right: 20px;">
                        <form action="${pageContext.request.contextPath}/post/search" method="get">
                            <input type="text" name="query" placeholder="検索..." class="search-input">
                            <button type="submit" class="search-btn">🔍</button>
                        </form>
                    </div>

                    <div class="auth-buttons">
                        <c:choose>
                            <c:when test="${not empty sessionScope.userId}">
                                <span style="font-size: 0.9rem; margin-right: 5px; color: #fff;">
                                    <c:out value="${sessionScope.userName}" />様
                                </span>
                                <a href="${pageContext.request.contextPath}/member/logout" class="auth-btn logout">ログアウト</a>
                            </c:when>
                            <c:otherwise>
                                <a href="${pageContext.request.contextPath}/member/login" class="auth-btn login">ログイン</a>
                                <a href="${pageContext.request.contextPath}/member/register" class="auth-btn register">会員登録</a>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </nav>

    <main class="main-content">
        <div class="container">
            <%-- Registration success message --%>
            <c:if test="${param.reg_success eq 'true'}">
                <div style="background-color: #e8f5e9; color: #2e7d32; padding: 15px; border: 1px solid #c8e6c9; border-radius: 5px; text-align: center; margin-bottom: 20px;">
                    <strong><c:out value="${param.user}" /></strong>様、新規会員登録が完了しました！早速ログインしてひろばを始めましょう。
                </div>
            </c:if>

            <%-- Post success message --%>
            <c:if test="${param.success eq 'posted'}">
                <div style="background-color: #e8f5e9; color: #2e7d32; padding: 15px; border: 1px solid #c8e6c9; border-radius: 5px; text-align: center; margin-bottom: 20px;">
                    記事が正常に投稿されました！
                </div>
            </c:if>

            <div class="content-wrapper">
                <section class="blog-posts">
                    <c:if test="${not empty selectedCategory}">
                        <div style="margin-bottom: 20px; padding-bottom: 10px; border-bottom: 1px solid #ddd;">
                            <h3 style="color: var(--primary-color);">カテゴリー: <c:out value="${selectedCategory}" /></h3>
                            <a href="${pageContext.request.contextPath}/" style="font-size: 0.9rem; color: #666;">(すべて表示)</a>
                        </div>
                    </c:if>

                    <c:choose>
                        <c:when test="${empty displayPosts}">
                            <p style="padding: 50px; text-align: center; color: #888;">記事が見つかりません。</p>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="post" items="${displayPosts}">
                                <%-- Remove HTML tags for preview and trim length --%>
                                <%-- Since doing this in JSTL is tricky without custom tags, we just output it safely. 
                                     However, since it's a preview, we can use fn:replace to strip basic tags if necessary.
                                     For simplicity, we'll output the first 150 chars --%>
                                <c:set var="preview" value="${post.content.replaceAll('<[^>]*>', '')}" />
                                <c:if test="${fn:length(preview) > 150}">
                                    <c:set var="preview" value="${fn:substring(preview, 0, 150)}..." />
                                </c:if>
                                
                                <article class="blog-post">
                                    <div class="post-header">
                                        <h2 class="post-title"><c:out value="${post.title}" /></h2>
                                        <div class="post-meta">
                                            <span class="post-date">📅 <fmt:formatDate value="${post.regDate}" pattern="yyyy年MM月dd日" /></span>
                                            <span class="post-category">
                                                <a href="${pageContext.request.contextPath}/?category=${post.category}" style="text-decoration: none; color: inherit;">
                                                    📚 <c:out value="${post.category}" />
                                                </a>
                                            </span>
                                            <span class="post-views" style="font-size: 0.8rem; color: #888; margin-left: 10px;">👁 ${post.viewCount}</span>
                                            <span class="post-likes" style="font-size: 0.8rem; color: #888; margin-left: 10px;">❤️ ${likeCounts[post.postId]}</span>
                                        </div>
                                    </div>
                                    <div class="post-content">
                                        <p><c:out value="${preview}" /></p>
                                    </div>
                                    <div class="post-footer">
                                        <a href="${pageContext.request.contextPath}/post/view?id=${post.postId}" class="read-more">続きを読む →</a>
                                    </div>
                                </article>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>

                    <%-- Pagination --%>
                    <c:if test="${totalPages > 1}">
                        <div class="pagination">
                            <c:if test="${currentPage > 1}">
                                <a href="${pageContext.request.contextPath}/?page=${currentPage - 1}&category=${selectedCategory}" class="page-link">←</a>
                            </c:if>

                            <c:forEach begin="1" end="${totalPages}" var="i">
                                <a href="${pageContext.request.contextPath}/?page=${i}&category=${selectedCategory}" 
                                   class="page-link ${i == currentPage ? 'active' : ''}">
                                    ${i}
                                </a>
                            </c:forEach>

                            <c:if test="${currentPage < totalPages}">
                                <a href="${pageContext.request.contextPath}/?page=${currentPage + 1}&category=${selectedCategory}" class="page-link">→</a>
                            </c:if>
                        </div>
                    </c:if>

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
                            <c:forEach var="entry" items="${categoryCounts}">
                                <li>
                                    <a href="${pageContext.request.contextPath}/?category=${entry.key}">
                                        <c:out value="${entry.key}" /> (${entry.value})
                                    </a>
                                </li>
                            </c:forEach>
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
                            <c:forEach var="recentPost" items="${recentPosts}">
                                <li>
                                    <a href="${pageContext.request.contextPath}/post/view?id=${recentPost.postId}"><c:out value="${recentPost.title}" /></a>
                                </li>
                            </c:forEach>
                        </ul>
                    </div>
                    
                    <div class="sidebar-widget">
                        <h3 class="widget-title">📈 アクセス統計</h3>
                        <div class="visitor-stats">
                            <p style="font-size: 0.9rem; color: var(--text-color); font-weight: 500;">
                                漢検学習仲間、今日もお疲れ様です！
                            </p>
                            <div class="stat-group">
                                <div class="stat-item-visitor">
                                    <span class="stat-number-visitor">
                                        <span id="today-visitors">${dailyVisits}</span>
                                    </span>
                                    <span class="stat-label-visitor">今日の訪問者 (Today)</span>
                                </div>
                                <div class="stat-item-visitor">
                                    <span class="stat-number-visitor">
                                        <span id="total-visitors">${totalVisits}</span>
                                    </span>
                                    <span class="stat-label-visitor">累計訪問者 (Total)</span>
                                </div>
                            </div>
                        </div>
                    </div>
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
                        <li><a href="${pageContext.request.contextPath}/">ホーム</a></li>
                        <li><a href="${pageContext.request.contextPath}/member/profile">筆者プロフィール</a></li>
                        <li><a href="${pageContext.request.contextPath}/contact">お問い合わせ</a></li>
                        <li><a href="${pageContext.request.contextPath}/sitemap">サイトマップ</a></li>
                    </ul>
                </div>
                <div class="footer-section">
                    <h4>プライバシー/管理</h4>
                    <ul>
                        <li><a href="${pageContext.request.contextPath}/privacy">プライバシーポリシー</a></li>
                        <li><a href="${pageContext.request.contextPath}/terms">利用規約</a></li>
                        <li><a href="${pageContext.request.contextPath}/member/login">ログイン/登録</a></li>
                        <li><a href="${pageContext.request.contextPath}/admin">管理者ページ</a></li>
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
