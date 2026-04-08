<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>「<c:out value="${query}" />」の検索結果 - 漢検ひろば</title>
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
                        <li><a href="${pageContext.request.contextPath}/member/mypage" class="nav-link">マイページ</a></li>
                    </c:if>
                </ul>
                
                <div style="display: flex; align-items: center;">
                    <div class="search-box" style="margin-right: 20px;">
                        <form action="${pageContext.request.contextPath}/post/search" method="get">
                            <input type="text" name="query" placeholder="検索..." class="search-input" value="<c:out value='${query}'/>">
                            <button type="submit" class="search-btn">🔍</button>
                        </form>
                    </div>

                    <div class="auth-buttons">
                        <c:choose>
                            <c:when test="${not empty sessionScope.userId}">
                                <span style="font-size: 0.9rem; margin-right: 5px; color: #555;">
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
            <div class="content-wrapper">
                <section class="blog-posts" style="width: 100%;">
                    <h2 style="margin-bottom: 20px;">
                        「<c:out value="${empty query ? '全件' : query}" />」の検索結果
                        <span style="font-size: 0.9em; color: #666; font-weight: normal;">(<c:out value="${fn:length(results)}"/> 件)</span>
                    </h2>
                    
                    <c:choose>
                        <c:when test="${empty results and not empty query}">
                            <div style="text-align: center; padding: 50px; background: #f9f9f9; border-radius: 8px;">
                                <p style="color: #888;">該当する記事が見つかりませんでした。</p>
                                <p style="color: #888; font-size: 0.9em;">別のキーワードでお試しください。</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <c:forEach var="post" items="${results}">
                                <article class="blog-post">
                                    <div class="post-header">
                                        <h2 class="post-title"><c:out value="${post.title}" /></h2>
                                        <div class="post-meta">
                                            <span class="post-date">📅 <fmt:formatDate value="${post.regDate}" pattern="yyyy年MM月dd日"/></span>
                                            <span class="post-category">📚 <c:out value="${post.category}" /></span>
                                            <span class="post-views" style="font-size: 0.8rem; color: #888; margin-left: 10px;">👁 ${post.viewCount}</span>
                                        </div>
                                    </div>
                                    <div class="post-content">
                                        <c:set var="snippet" value="${post.content.replaceAll('<[^>]*>', '')}" />
                                        <c:if test="${fn:length(snippet) > 100}">
                                            <c:set var="snippet" value="${fn:substring(snippet, 0, 100)}..." />
                                        </c:if>
                                        <p><c:out value="${snippet}" /></p>
                                    </div>
                                    <div class="post-footer">
                                        <a href="${pageContext.request.contextPath}/post/view?id=${post.postId}" class="read-more">続きを読む →</a>
                                    </div>
                                </article>
                            </c:forEach>
                        </c:otherwise>
                    </c:choose>
                </section>
            </div>
        </div>
    </main>

    <footer class="footer">
        <div class="container">
            <div class="footer-content-wrapper">
                <div class="footer-section">
                    <h4>📚 漢検ひろばについて</h4>
                    <p>漢検合格を目指す全ての方に向けた、日々の学習記録と情報共有のためのブログです。一緒に一文字ずつ、着実に目標を達成しましょう。</p>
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
