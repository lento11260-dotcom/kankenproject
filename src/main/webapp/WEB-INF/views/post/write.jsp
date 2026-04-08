<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>記事を書く - 漢検ひろば</title>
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
                            <input type="text" name="query" placeholder="検索..." class="search-input">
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
            <div class="post-detail">
                <div class="blog-post-detail">
                    <h2 class="post-title-detail" style="border-bottom: none; margin-bottom: 10px;">新しい記事を書く</h2>
                    <p style="color: #666; margin-bottom: 30px;">学習の記録を残しましょう。</p>

                    <c:if test="${param.error eq 'empty'}">
                        <div style="background-color: #f8d7da; color: #721c24; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                            タイトルと本文は必須入力です。
                        </div>
                    </c:if>
                    <c:if test="${param.error eq 'fail'}">
                        <div style="background-color: #f8d7da; color: #721c24; padding: 15px; border-radius: 5px; margin-bottom: 20px;">
                            投稿に失敗しました。時間をおいて再試行してください。
                        </div>
                    </c:if>

                    <c:choose>
                        <c:when test="${empty sessionScope.userId}">
                            <div style="background-color: #fff3cd; color: #856404; padding: 20px; border: 1px solid #ffeaa7; border-radius: 5px; text-align: center;">
                                <p style="margin-bottom: 15px;">記事を投稿するには<a href="${pageContext.request.contextPath}/member/login" style="color: #3b5998; font-weight: bold; margin: 0 5px;">ログイン</a>が必要です。</p>
                                <a href="${pageContext.request.contextPath}/member/login" class="submit-btn" style="text-decoration: none; display: inline-block;">ログインページへ</a>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <form action="${pageContext.request.contextPath}/post/write" method="post">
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
                        </c:otherwise>
                    </c:choose>
                </div>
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
                        <li><a href="${pageContext.request.contextPath}/profile">筆者プロフィール</a></li>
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
