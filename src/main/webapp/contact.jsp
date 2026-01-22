<%@ page language="java" contentType="text/html; charset=UTF-8"%>
<% String userId = (String) session.getAttribute("userId"); String userName = (String) session.getAttribute("userName"); %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>お問い合わせ - 漢検ひろば</title>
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
            
            <div class="contact-container-flex">
                
                <section class="contact-form-section contact-wrapper">
                    <h2 class="section-title contact-title">📩 学習相談フォーム</h2>
                    <p class="section-subtitle">漢検学習に関するご質問やご相談、ブログへのご意見をお気軽にお寄せください。</p>
                    
                    <form class="contact-form" action="contact-confirm.jsp" method="post">
                        <div class="form-group">
                            <label for="name">お名前 <span class="required">*</span></label>
                            <input type="text" id="name" name="name" class="form-input" required placeholder="例: 漢検太郎">
                        </div>
                        
                        <div class="form-group">
                            <label for="email">メールアドレス <span class="required">*</span></label>
                            <input type="email" id="email" name="email" class="form-input" required placeholder="例: study@kanken.com">
                        </div>
                        
                        <div class="form-group">
                            <label for="kanken-level">相談内容のカテゴリ <span class="required">*</span></label>
                            <select id="kanken-level" name="kanken-level" class="form-select" required>
                                <option value="">選択してください</option>
                                <option value="beginner">これから始める方 (学習初期相談)</option>
                                <option value="level">現在の級や目標級に関する相談</option>
                                <option value="method">具体的な学習方法に関する相談</option>
                                <option value="error">記事の誤字・誤植の報告</option>
                                <option value="other">その他</option>
                            </select>
                                </div>

                                <div class="form-group">
                                    <label for="message" class="form-label">メッセージ・相談内容 * <span style="font-size: 0.8em; color: var(--light-text);">(具体的な状況を詳しく書いてください)</span></label>
                                    <textarea id="message" name="message" class="form-textarea" rows="8" required></textarea>
                                </div>

                                <div class="form-group privacy-agreement">
                                    <label class="checkbox-label">
                                        <input type="checkbox" name="privacy" class="form-checkbox" required>
                                        <span class="checkbox-text"><a href="privacy.jsp" target="_blank" style="color: var(--secondary-color);">プライバシーポリシー</a>に同意します *</span>
                                    </label>
                                </div>

                                <div class="form-actions">
                                    <button type="submit" class="submit-btn">送信する</button>
                                    <button type="reset" class="reset-btn">リセット</button>
                                </div>
                            </form>
                        </section>
                
                <section class="faq-section">
                    <h2 class="section-title faq-title">💡 よくある質問 (FAQ)</h2>
                    <p class="section-subtitle">お問い合わせの前に、こちらをご確認ください。</p>
                    <div class="faq-list">
                        <div class="faq-item">
                            <div class="faq-question">
                                <h3>どの漢検級から始めるべきですか？</h3>
                                <span class="faq-toggle">+</span>
                            </div>
                            <div class="faq-answer">
                                <p>初めての方は**3級（中学校卒業程度）**からの受験をお勧めします。基礎を確認したい場合は4級から、自信がある方は準2級から挑戦するのも良いでしょう。まずは過去問を見て、自分の得意・不得意を把握することが重要です。</p>
                            </div>
                        </div>
                        <div class="faq-item">
                            <div class="faq-question">
                                <h3>勉強時間の目安は？</h3>
                                <span class="faq-toggle">+</span>
                            </div>
                            <div class="faq-answer">
                                <p>**2級合格**のためには、一般的に**60時間〜100時間程度**の学習時間が必要と言われています。毎日30分〜1時間の学習を3ヶ月継続するのが理想的です。ただし、個人差が大きいため、ご自身のペースに合わせて計画を立てましょう。</p>
                            </div>
                        </div>
                        <div class="faq-item">
                            <div class="faq-question">
                                <h3>記事のコメントとフォームの違いは？</h3>
                                <span class="faq-toggle">+</span>
                            </div>
                            <div class="faq-answer">
                                <p>記事のコメントは**公開**され、その記事に対する意見交換に使われます。この学習相談フォームは**非公開**で運営者へ直接メッセージを送るためのものです。個人的な学習相談や機密性の高い内容、サイトへのご意見はこちらをご利用ください。</p>
                            </div>
                        </div>
                        <div class="faq-item">
                            <div class="faq-question">
                                <h3>おすすめの参考書はありますか？</h3>
                                <span class="faq-toggle">+</span>
                            </div>
                            <div class="faq-answer">
                                <p>「漢検 漢字学習ステップ」シリーズが基礎固めに最適です。実践演習には「本試験型 漢検試験問題集」をお勧めしています。当ブログでも、級別のおすすめ教材レビュー記事を随時更新中です。</p>
                            </div>
                        </div>
                    </div>
                </section>

            </div> </div>
    </main>
    
    <footer class="footer">
        </footer>

    <script>
        // FAQ Toggle functionality
        document.querySelectorAll('.faq-question').forEach(question => {
            question.addEventListener('click', () => {
                const faqItem = question.parentElement;
                const answer = faqItem.querySelector('.faq-answer');
                const toggle = question.querySelector('.faq-toggle');
                
                // 다른 FAQ 닫기 기능 추가 (선택 사항이지만 사용자 경험 개선)
                document.querySelectorAll('.faq-item.active').forEach(otherItem => {
                    if (otherItem !== faqItem) {
                        otherItem.classList.remove('active');
                        otherItem.querySelector('.faq-answer').style.maxHeight = '0';
                        otherItem.querySelector('.faq-toggle').textContent = '+';
                    }
                });
                
                faqItem.classList.toggle('active');
                
                if (faqItem.classList.contains('active')) {
                    answer.style.maxHeight = answer.scrollHeight + 'px';
                    toggle.textContent = '-';
                } else {
                    answer.style.maxHeight = '0';
                    toggle.textContent = '+';
                }
            });
        });
    </script>
</body>
</html>