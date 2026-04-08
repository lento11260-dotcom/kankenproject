<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>サイトマップ - 漢検ひろば</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
</head>
<body>
    <main class="main-content">
        <div class="container" style="padding: 40px; background: white; border-radius: 8px;">
            <h2 style="color: var(--primary-color); margin-bottom: 20px; border-bottom: 2px solid #ddd; padding-bottom: 10px;">サイトマップ (Site Map)</h2>
            
            <p style="margin-bottom: 40px; color: #555; font-size: 1.05rem; line-height: 1.6;">
                本サイト「漢検ひろば」の全コンテンツへのアクセス経路を一覧でご確認いただけます。目的のページへすぐに移動したい場合にご利用ください。全ての記事があなたの漢検合格に役立つことを願っています。
            </p>

            <div style="display: flex; gap: 50px;">
                <div style="flex: 1;">
                    <h3 style="color: var(--primary-color); border-bottom: 1px solid var(--accent-color); padding-bottom: 5px; margin-top: 0;">📝 学習コンテンツと投稿機能</h3>
                    <ul style="list-style: none; padding-left: 0;">
                        <li><a href="${pageContext.request.contextPath}/">**ホーム (最新記事一覧)**</a> - 新しい学習記録や対策記事をチェック</li>
                        <li><a href="search.jsp">記事検索</a> - 過去の投稿をキーワードで検索</li>
                        <li><a href="write.jsp">記事を書く</a> - あなた自身のひろばを投稿</li>
                        
                        <li style="margin-top: 20px;">**カテゴリー別記事一覧**</li>
                        <ul style="padding-left: 20px; list-style-type: '👉 '; color: #666;">
                            <li><a href="kanken.jsp?category=漢検学習">漢検学習 (級別対策・重要漢字)</a></li>
                            <li><a href="kanken.jsp?category=学習法">学習法 (暗記テクニック・計画)</a></li>
                            <li><a href="kanken.jsp?category=基礎学習">基礎学習 (部首・読み方など基礎知識)</a></li>
                        </ul>
                    </ul>
                </div>

                <div style="flex: 1;">
                    <h3 style="color: var(--primary-color); border-bottom: 1px solid var(--accent-color); padding-bottom: 5px; margin-top: 0;">👤 ユーザー & サイト運営情報</h3>
                    <ul style="list-style: none; padding-left: 0;">
                        <li><a href="profile.jsp">筆者プロフィール</a> - ブログ運営者の紹介</li>
                        <li><a href="contact.jsp">お問い合わせフォーム</a> - 質問や要望を送信</li>

                        <li style="margin-top: 20px;">**アカウント / 法的情報**</li>
                        <ul style="padding-left: 20px; list-style-type: '🔹 '; color: #666;">
                            <li><a href="login.jsp">ログイン</a> / <a href="register.jsp">新規会員登録</a></li>
                            <li><a href="privacy.jsp">プライバシーポリシー</a></li>
                            <li><a href="terms.jsp">利用規約</a></li>
                            <li><a href="admin.jsp">管理者ページ</a> (要ログイン)</li>
                        </ul>
                    </ul>
                </div>
            </div>
        </div>
    </main>

    </body>
</html>