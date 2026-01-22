<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<% String userId = (String) session.getAttribute("userId"); String userName = (String) session.getAttribute("userName"); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>プロフィール - 漢検ひろば</title>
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
            <div class="profile-detail">
                <div class="profile-header">
                    <div class="profile-avatar-large"></div>
                    <div class="profile-info">
                        <h2 class="profile-name">漢字学習者</h2>
                        <p class="profile-title">漢検2級合格を目指す学習者</p>
                        <div class="profile-stats">
                            <div class="stat-item">
                                <span class="stat-number">365</span>
                                <span class="stat-label">学習日数</span>
                            </div>
                            <div class="stat-item">
                                <span class="stat-number">2,136</span>
                                <span class="stat-label">覚えた漢字</span>
                            </div>
                            <div class="stat-item">
                                <span class="stat-number">847</span>
                                <span class="stat-label">四字熟語</span>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="profile-content">
                    <section class="profile-section">
                        <h3 class="section-title">学習歴</h3>
                        <div class="timeline">
                        <div class="timeline-item">
                                <div class="timeline-date">2019年1月</div>
                                <div class="timeline-content">
                                    <h4>JLPT N3 合格</h4>
                                    <p>基礎文法と日常会話表現を中心に学習を進め、学習開始から3ヶ月でN3に合格しました。</p>
                                </div>
                            </div>
                        <div class="timeline-item">
                                <div class="timeline-date">2019年8月</div>
                                <div class="timeline-content">
                                    <h4>JLPT N2 合格</h4>
                                    <p>読解力と語彙力の強化に取り組み、ニュース記事やアニメを活用した学習でN2に合格しました。</p>
                                </div>
                            </div>
                            <div class="timeline-item">
                                <div class="timeline-date">2022年8月</div>
                                <div class="timeline-content">
                                    <h4>JLPT N1 合格</h4>
                                    <p>高度な読解力と高級語彙を中心に学習を重ね、毎日一生懸命勉強した結果、N1に合格しました。	</p>
                                </div>
                            </div>
                            <div class="timeline-item">
                                <div class="timeline-date">2026年８月</div>
                                <div class="timeline-content">
                                    <h4>JPT 865点 取得</h4>
                                    <p>3ヶ月の集中学習で高得点を達成。現在はさらなるレベルアップを目指して学習を続けています。</p>
                                </div>
                            </div>
                            <div class="timeline-item">
                                <div class="timeline-date">2026年1月</div>
                                <div class="timeline-content">
                                    <h4>漢検2級挑戦中</h4>
                                    <p>漢検2級合格を目標に、毎日2時間以上は学習し、実力強化に取り組んでいます。</p>
                                </div>
                            </div>
                            <div class="timeline-item">
                                <div class="timeline-date">2026年12月</div>
                                <div class="timeline-content">
                                    <h4>漢検準1級に挑戦</h4>
                                    <p>漢検2級を合格した後、さらに準1級に挑戦します。</p>
                                </div>
                            </div>
                        </div>
                    </section>

                    <section class="profile-section">
                        <h3 class="section-title">学習方法</h3>
                        <div class="study-methods">
                            <div class="method-card">
                                <h4>📚 漢字ドリル</h4>
                                <p>毎日10個の漢字を書き取り練習。意味と読み方を同時に覚える。</p>
                            </div>
                            <div class="method-card">
                                <h4>📖 過去問演習</h4>
                                <p>週末に過去5年分の問題を解き、弱点分析を行う。</p>
                            </div>
                            <div class="method-card">
                                <h4>🎴 暗記カード</h4>
                                <p>通勤時間に四字熟語と慣用句の暗記カードを復習。</p>
                            </div>
                        </div>
                    </section>

                    <section class="profile-section">
                        <h3 class="section-title">目標</h3>
                        <div class="goals">
                            <div class="goal-item">
                                <span class="goal-icon">🎯</span>
                                <div class="goal-content">
                                    <h4>漢検2級合格</h4>
                                    <p>2025年春の試験で合格を目指す</p>
                                </div>
                            </div>
                            <div class="goal-item">
                                <span class="goal-icon">📖</span>
                                <div class="goal-content">
                                    <h4>漢検準1級</h4>
                                    <p>2級合格後、準1級に挑戦する</p>
                                </div>
                            </div>
                            <div class="goal-item">
                                <span class="goal-icon">✍️</span>
                                <div class="goal-content">
                                    <h4>日本語能力向上</h4>
                                    <p>漢字知識を活かして日本語表現を豊かにする</p>
                                </div>
                            </div>
                        </div>
                    </section>

                   <section class="profile-section">
                        <h3 class="section-title">好きな漢字</h3>
                        <div class="favorite-kanji">
                            <div class="kanji-item">
                                <span class="kanji-char">雅</span>
                                <span class="kanji-meaning">みやび</span>
                            </div>
                            <div class="kanji-item">
                                <span class="kanji-char">誓う</span>
                                <span class="kanji-meaning">ちか</span>
                            </div>
                            <div class="kanji-item">
                                <span class="kanji-char">礎</span>
                                <span class="kanji-meaning">いしずえ</span>
                            </div>
                            <div class="kanji-item">
                                <span class="kanji-char">懇ろ</span>
                                <span class="kanji-meaning">ねんご</span>
                            </div>
                                  <div class="kanji-item">
                                <span class="kanji-char">擁護</span>
                                <span class="kanji-meaning">ようご</span>
                            </div>
                            <div class="kanji-item">
                                <span class="kanji-char">唯一</span>
                                <span class="kanji-meaning">ゆいいつ</span>
                            </div>
                            <div class="kanji-item">
                                <span class="kanji-char">眺望</span>
                                <span class="kanji-meaning">ちょうぼう</span>
                            </div>
                            <div class="kanji-item">
                                <span class="kanji-char">普請</span>
                                <span class="kanji-meaning">ふしん</span>
                            </div>
                        <div class="kanji-item">
                                <span class="kanji-char">彼岸</span>
                                <span class="kanji-meaning">ひがん</span>
                            </div>
                            <div class="kanji-item">
                                <span class="kanji-char">権化</span>
                                <span class="kanji-meaning">ごんげ</span>
                            </div>
                            <div class="kanji-item">
                                <span class="kanji-char">郷愁</span>
                                <span class="kanji-meaning">きょうしゅう</span>
                            </div>
                            <div class="kanji-item">
                                <span class="kanji-char">丼鉢</span>
                                <span class="kanji-meaning">どんぶりばち</span>
                            </div>
                    </section>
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