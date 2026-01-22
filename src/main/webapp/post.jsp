<%@page import="model.PostDTO"%>
<%@page import="model.PostDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="model.CommentDAO" %>
<%@ page import="model.CommentDTO" %>
<%@ page import="model.LikeDAO" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    String idParam = request.getParameter("id");
    if (idParam == null || idParam.isEmpty()) {
        response.sendRedirect("kanken.jsp");
        return;
    }
    int id = 0;
    if (idParam.matches("\\d+")) {
        id = Integer.parseInt(idParam);
    } else {
        response.sendRedirect("kanken.jsp");
        return;
    }
    PostDAO postDAO = new PostDAO();
    PostDTO currentPost = postDAO.getPostById(id);
    if (currentPost == null) {
        response.sendRedirect("kanken.jsp?error=notfound");
        return;
    }
    postDAO.incrementViewCount(id);
    currentPost.setViewCount(currentPost.getViewCount() + 1);
    CommentDAO commentDAO = new CommentDAO();
    List<CommentDTO> comments = commentDAO.getCommentsByPostId(id);
    String currentUserId = (String) session.getAttribute("userId");
    String currentUserName = "ゲスト";
    if (currentUserId != null) {
        if (session.getAttribute("userName") == null) {
            currentUserName = currentUserId;
            session.setAttribute("userName", currentUserName);
        } else {
            currentUserName = (String) session.getAttribute("userName");
        }
    } else {
        currentUserId = null;
        currentUserName = "ゲスト";
    }
    LikeDAO likeDAO = new LikeDAO();
    int likeCount = likeDAO.getPostLikeCount(id);
    boolean hasLiked = false;
    if (currentUserId != null) {
        hasLiked = likeDAO.hasPostLike(id, currentUserId);
    }
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy.MM.dd HH:mm");
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy年MM月dd日");
    String displayUserId = currentUserId;
    String displayUserName = currentUserName;
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><%= currentPost.getTitle() %> - 漢検ひろば</title>
<link rel="stylesheet" href="css/kanken.css">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@300;400;500&family=Noto+Serif+JP:wght@300;400&display=swap" rel="stylesheet">
<style>
/* コメントセクションの基本スタイル (kanken.cssに追加すべき内容) */
.comments-title {
    border-bottom: 2px solid var(--primary-color);
    padding-bottom: 5px;
    margin-bottom: 20px;
}
.comment {
    border-bottom: 1px dashed #eee;
    padding-bottom: 15px;
    margin-bottom: 20px !important;
}
.comment:last-child {
    border-bottom: none;
}
.comment-author {
    color: #3b5998; /* primary-color と類似に設定 */
}
.comment-form textarea {
    border: 1px solid #ccc;
    border-radius: 5px;
}
.comment-submit {
    transition: background-color 0.3s;
}
.comment-submit:hover:enabled {
    background-color: #4cae4c !important;
}
.delete-comment-btn {
    transition: background-color 0.3s;
}
.delete-comment-btn:hover {
    background-color: #fdd;
}
.edit-comment-btn {
    transition: background-color 0.3s;
}
.edit-comment-btn:hover {
    background-color: #e3f2fd;
}
.save-comment-btn:hover {
    background-color: #4cae4c !important;
}
.cancel-comment-btn:hover {
    background-color: #f5f5f5;
}

/* ★カスタムモーダルのスタイル (追加)★ */
.modal-overlay {
    position: fixed;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: rgba(0, 0, 0, 0.6);
    display: flex;
    justify-content: center;
    align-items: center;
    z-index: 1000;
    display: none; /* 初期は非表示 */
}
.modal-content {
    background: white;
    padding: 30px;
    border-radius: 10px;
    box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3);
    max-width: 400px;
    width: 90%;
    font-family: 'Noto Sans JP', sans-serif;
    text-align: left;
}
.modal-btn {
    padding: 8px 15px;
    border: none;
    border-radius: 5px;
    cursor: pointer;
    font-weight: 500;
}
.modal-btn.ok {
    background-color: var(--primary-color, #3b5998);
    color: white;
}
.modal-btn.cancel {
    background-color: #e0e0e0;
    color: #333;
}
</style>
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

<!-- ネビゲーション メニュー HTML 復元および修正 -->
<nav class="navigation">
    <div class="container">
        <div class="nav-wrapper">
            <ul class="nav-menu">
                <li><a href="kanken.jsp" class="nav-link">ホーム</a></li>
                <li><a href="profile.jsp" class="nav-link">プロフィール</a></li>
                <li><a href="write.jsp" class="nav-link">記事を書く</a></li>
                <li><a href="contact.jsp" class="nav-link">お問い合わせ</a></li>
                <% if (currentUserId != null) { %>
                <li><a href="mypage.jsp" class="nav-link" style="font-weight:bold;color:#2563eb;">マイページ</a></li>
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
                        if (displayUserId != null) {
                    %>
                            <span style="font-size: 0.9rem; margin-right: 5px; color: #555;"><%= displayUserName %>様</span>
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
                <article class="blog-post-detail">
                    <div class="post-header">
                        <h1 class="post-title-detail"><%= currentPost.getTitle() %></h1>
                        <div class="post-meta" style="display: flex; justify-content: space-between; align-items: center;">
    <div>
        <span class="post-date">📅 <%= dateFormat.format(currentPost.getRegDate()) %></span>
        <span class="post-category">🔖 <%= currentPost.getCategory() %></span>
        <span class="post-views" style="font-size: 0.9rem; color: #888; margin-left: 10px;">👁 <%= currentPost.getViewCount() %></span>
        <span class="post-author" style="font-size: 0.9rem; color: #888; margin-left: 10px;">✍ <%= currentPost.getUserName() %></span>
    </div>
    <div style="display: flex; gap: 10px;">
        <% if (currentUserId != null && currentUserId.equals(currentPost.getUserId())) { %>
            <a href="editPost.jsp?id=<%= currentPost.getPostId() %>" class="edit-post-btn" style="padding: 8px 15px; border: 1px solid #3498db; background: #fff; color: #3498db; cursor: pointer; border-radius: 5px; text-decoration: none; font-size: 0.9rem;">編集</a>
            <button onclick="deletePost(<%= currentPost.getPostId() %>)" class="delete-post-btn" style="padding: 8px 15px; border: 1px solid #e74c3c; background: #fff; color: #e74c3c; cursor: pointer; border-radius: 5px; font-size: 0.9rem;">削除</button>
        <% } %>
    </div>
</div>
                    </div>
                    <div class="post-content-detail"><%= currentPost.getContent() %>
                    </div>
                    <div class="post-footer-detail" style="margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee;">
                        <div class="post-tags">
                            <%
                                String[] tags = currentPost.getTagsArray();
                                if (tags != null && tags.length > 0) {
                                    for(String tag : tags) {
                                        if (tag != null && !tag.trim().isEmpty()) {
                            %>
                                <span class="tag"><%= tag.trim() %></span>
                            <%
                                        }
                                    }
                                }
                            %>
                        </div>
                        <div class="post-navigation" style="display: flex; justify-content: space-between; margin-top: 30px;">
                            <a href="kanken.jsp" class="nav-home">ホームへ</a>
                        </div>
                    </div>
                </article>
                
                <div class="comments-section" style="margin-top: 50px;">
                    <h3 class="comments-title">コメント (<%= comments.size() %>件)</h3>
                    
                    <!-- 1. コメントリスト -->
                    <div class="comment-list" id="commentList" style="margin-bottom: 30px;">
<%
    if (comments.isEmpty()) {
%>
    <p id="noCommentMessage" style="text-align: center; color: #aaa; padding: 20px; border: 1px dashed #ddd; border-radius: 5px;">まだコメントがありません。</p>
<%
    } else {
        // 댓글을 parentId 기준으로 트리 구조로 변환
        Map<Integer, List<CommentDTO>> replyMap = new HashMap<>();
        for (CommentDTO c : comments) {
            int parent = c.getParentId();
            if (!replyMap.containsKey(parent)) replyMap.put(parent, new ArrayList<>());
            replyMap.get(parent).add(c);
        }
        // Stack을 사용한 반복문으로 트리 구조 HTML 생성 (CommentNode 대신 Object[] 사용)
        StringBuilder commentHtml = new StringBuilder();
        List<CommentDTO> roots = replyMap.get(0);
        if (roots != null) {
            Stack<Object[]> stack = new Stack<>(); // Object[0]=CommentDTO, Object[1]=Integer depth
            for (int i = roots.size() - 1; i >= 0; i--) {
                stack.push(new Object[]{roots.get(i), 0});
            }
            while (!stack.isEmpty()) {
                Object[] node = stack.pop();
                CommentDTO comment = (CommentDTO) node[0];
                int depth = (Integer) node[1];
                commentHtml.append("<div class=\"comment\" id=\"comment-").append(comment.getCommentId()).append("\" style=\"display: flex; gap: 15px; margin-bottom: 20px; border-bottom: 1px dashed #eee; padding-bottom: 15px; margin-left:").append(depth*32).append("px;\">");
                commentHtml.append("<div class=\"comment-avatar\" style=\"width: 50px; height: 50px; background: #ddd; border-radius: 50%; flex-shrink: 0;\"></div>");
                commentHtml.append("<div class=\"comment-content\" style=\"flex-grow: 1;\">");
                commentHtml.append("<div class=\"comment-header\" style=\"margin-bottom: 5px; display: flex; justify-content: space-between; align-items: center;\">");
                commentHtml.append("<div>");
                commentHtml.append("<span class=\"comment-author\" style=\"font-weight: bold;\">").append(comment.getUserName()).append("</span>");
                commentHtml.append("<span class=\"comment-date\" style=\"font-size: 0.8rem; color: #888; margin-left: 10px;\">").append(sdf.format(comment.getRegDate())).append("</span>");
                commentHtml.append("</div>");
                if (currentUserId != null && currentUserId.equals(comment.getUserId())) {
                    commentHtml.append("<div style=\"display: flex; gap: 5px;\">");
                    commentHtml.append("<button onclick=\"editComment(").append(comment.getCommentId()).append(")\" class=\"edit-comment-btn\" style=\"padding: 3px 8px; border: 1px solid #3498db; background: #fff; color: #3498db; cursor: pointer; border-radius: 3px; font-size: 0.8rem;\">編集</button>");
                    commentHtml.append("<button onclick=\"deleteComment(").append(comment.getCommentId()).append(")\" class=\"delete-comment-btn\" style=\"padding: 3px 8px; border: 1px solid #e74c3c; background: #fff; color: #e74c3c; cursor: pointer; border-radius: 3px; font-size: 0.8rem;\">削除</button>");
                    commentHtml.append("</div>");
                }
                commentHtml.append("</div>");
                commentHtml.append("<p class=\"comment-text\" id=\"comment-text-").append(comment.getCommentId()).append("\">").append(comment.getContent().replace("\n", "<br>")).append("</p>");
                commentHtml.append("<div id=\"comment-edit-form-").append(comment.getCommentId()).append("\" style=\"display: none; margin-top: 10px;\">");
                commentHtml.append("<textarea id=\"comment-edit-textarea-").append(comment.getCommentId()).append("\" style=\"width: 100%; height: 80px; padding: 8px; border: 1px solid #ccc; border-radius: 5px; font-family: inherit; resize: vertical;\">").append(comment.getContent()).append("</textarea>");
                commentHtml.append("<div style=\"display: flex; gap: 5px; margin-top: 5px; justify-content: flex-end;\">");
                commentHtml.append("<button onclick=\"saveComment(").append(comment.getCommentId()).append(")\" class=\"save-comment-btn\" style=\"padding: 5px 12px; border: 1px solid #5cb85c; background: #5cb85c; color: white; cursor: pointer; border-radius: 3px; font-size: 0.8rem;\">保存</button>");
                commentHtml.append("<button onclick=\"cancelEditComment(").append(comment.getCommentId()).append(")\" class=\"cancel-comment-btn\" style=\"padding: 5px 12px; border: 1px solid #999; background: #fff; color: #666; cursor: pointer; border-radius: 3px; font-size: 0.8rem;\">キャンセル</button>");
                commentHtml.append("</div></div>");
                if (currentUserId != null) {
                    commentHtml.append("<div style=\"margin-top:8px;\">");
                    commentHtml.append("<button class=\"reply-btn\" onclick=\"showReplyForm(").append(comment.getCommentId()).append(")\" style=\"font-size:0.85rem; color:#2563eb; background:none; border:none; cursor:pointer;\">返信</button>");
                    commentHtml.append("</div>");
                    commentHtml.append("<form class=\"reply-form\" id=\"reply-form-").append(comment.getCommentId()).append("\" style=\"display:none; margin-top:8px;\">");
                    commentHtml.append("<input type=\"hidden\" name=\"postId\" value=\"").append(id).append("\">");
                    commentHtml.append("<input type=\"hidden\" name=\"parentId\" value=\"").append(comment.getCommentId()).append("\">");
                    commentHtml.append("<textarea name=\"commentContent\" placeholder=\"返信内容を入力...\" style=\"width:100%; height:60px; padding:8px; margin-bottom:6px; border-radius:5px; border:1px solid #ccc;\"></textarea>");
                    commentHtml.append("<button type=\"button\" onclick=\"submitReply(").append(comment.getCommentId()).append(")\" class=\"comment-submit\" style=\"padding:6px 16px; background:#5cb85c; color:#fff; border:none; border-radius:5px;\">返信を投稿</button>");
                    commentHtml.append("</form>");
                }
                List<CommentDTO> children = replyMap.get(comment.getCommentId());
                if (children != null) {
                    for (int i = children.size() - 1; i >= 0; i--) {
                        stack.push(new Object[]{children.get(i), depth + 1});
                    }
                }
                commentHtml.append("</div></div>");
            }
        }
        out.print(commentHtml.toString());
    }
%>
</div>

<!-- コメント投稿フォーム追加 -->
<% if (currentUserId != null) { %>
<form id="commentForm" method="post" style="margin-bottom: 30px;">
    <input type="hidden" name="postId" value="<%= id %>">
    <textarea name="commentContent" placeholder="コメント内容を入力..." style="width:100%; height:80px; padding:8px; border-radius:5px; border:1px solid #ccc; font-family:inherit; resize:vertical; margin-bottom:8px;"></textarea>
    <button type="submit" class="comment-submit" style="padding:8px 16px; background:#5cb85c; color:#fff; border:none; border-radius:5px;">コメントを投稿</button>
</form>
<% } else { %>
<p style="text-align:center; color:#888; margin-bottom:30px;">コメントするにはログインが必要です。</p>
<% } %>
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
    
    <!-- ★カスタムアラート/確認モーダル (追加)★ -->
    <div id="customModal" class="modal-overlay">
        <div class="modal-content">
            <p id="modalMessage"></p>
            <div id="modalButtons" style="display:flex; justify-content: flex-end; gap: 10px; margin-top: 20px;">
                <button id="modalCancel" class="modal-btn cancel" style="display:none;">キャンセル</button>
                <button id="modalOk" class="modal-btn ok">OK</button>
            </div>
        </div>
    </div>

    
    <!-- ============================================== -->
    <!-- AJAX 処理 JavaScript (alert/confirm をカスタムモーダルに置き換え) -->
    <!-- ============================================== -->
    <script>
        // ★ カスタムモーダル処理 ★
        const customModal = document.getElementById('customModal');
        const modalMessage = document.getElementById('modalMessage');
        const modalOk = document.getElementById('modalOk');
        const modalCancel = document.getElementById('modalCancel');

        /**
         * Custom Alert (window.alert の代替)
         * @param {string} message 
         */
        function showCustomAlert(message) {
            modalMessage.textContent = message;
            modalOk.textContent = 'OK';
            modalOk.onclick = () => { customModal.style.display = 'none'; };
            modalCancel.style.display = 'none'; // キャンセルボタンを非表示
            customModal.style.display = 'flex';
        }

        /**
         * Custom Confirm (window.confirm の代替)
         * @param {string} message 
         * @param {function} onConfirm コメント削除を実行するコールバック関数
         */
        function showCustomConfirm(message, onConfirm) {
            modalMessage.textContent = message;
            
            // OK ボタンの設定
            modalOk.textContent = 'はい (削除)';
            modalOk.onclick = () => {
                customModal.style.display = 'none';
                onConfirm(); // 実行
            };

            // キャンセルボタンの設定
            modalCancel.textContent = 'キャンセル';
            modalCancel.style.display = 'inline-block';
            modalCancel.onclick = () => { 
                customModal.style.display = 'none'; 
            };
            
            customModal.style.display = 'flex';
        }


        // コメント登録処理
        document.addEventListener('DOMContentLoaded', function() {
            const commentForm = document.getElementById('commentForm');
            if (commentForm) {
                commentForm.addEventListener('submit', function(e) {
                    e.preventDefault(); 
                    
                    const form = e.target;
                    const formData = new FormData(form);
                    // フォームデータのフィールド名を commentContent に合わせる
                    const content = formData.get('commentContent'); 
                    
                    if (!content || content.trim() === '') {
                        showCustomAlert("コメント内容を入力してください。");
                        return;
                    }

                    // 投稿ボタンを非活性化 (二重クリック防止)
                    const submitButton = form.querySelector('.comment-submit');
                    submitButton.disabled = true;
                    submitButton.textContent = '投稿中...';
                    
                    // writeComment.jspへPOST送信
                    fetch('writeComment.jsp', { 
                        method: 'POST',
                        // JSPでgetParameter()を使うため、x-www-form-urlencoded形式で送信
                        body: new URLSearchParams(formData) 
                    })
                    .then(response => {
                        // JSPが応答するテキストを読み取り
                        return response.text();
                    }) 
                    .then(responseText => {
                        const trimmedResponse = responseText.trim();
                        // writeComment.jspが "SUCCESS" を返すことを期待
                        if (trimmedResponse === 'SUCCESS') {
                            // 成功した場合、カスタムアラート表示後にページをリロードしてコメントリストを更新
                            showCustomAlert("コメントが正常に投稿されました。ページを更新します。");
                            setTimeout(() => {
                                window.location.reload();
                            }, 1000);
                        } else {
                            // エラーメッセージの表示
                            showCustomAlert("コメント投稿中にエラーが発生しました: " + (trimmedResponse || "サーバー応答なし"));
                        }
                    })
                    .catch(error => {
                        console.error('Error submitting comment:', error);
                        showCustomAlert("通信エラーが発生しました。再度お試しください。");
                    })
                    .finally(() => {
                        // 処理完了後、ボタンを元に戻す
                        const submitButton = form.querySelector('.comment-submit');
                        submitButton.disabled = false;
                        submitButton.textContent = '投稿する';
                    });
                });
            }
        });
        
        /**
         * コメント編集モードに切り替え
         * @param {number} commentId 
         */
        function editComment(commentId) {
            // コメントテキストを非表示
            const commentText = document.getElementById('comment-text-' + commentId);
            const editForm = document.getElementById('comment-edit-form-' + commentId);
            const editTextarea = document.getElementById('comment-edit-textarea-' + commentId);
            
            if (commentText && editForm) {
                commentText.style.display = 'none';
                editForm.style.display = 'block';
                // テキストエリアにフォーカス
                if (editTextarea) {
                    editTextarea.focus();
                    // カーソルを末尾に移動
                    editTextarea.setSelectionRange(editTextarea.value.length, editTextarea.value.length);
                }
            }
        }

        /**
         * コメント編集をキャンセル
         * @param {number} commentId 
         */
        function cancelEditComment(commentId) {
            const commentText = document.getElementById('comment-text-' + commentId);
            const editForm = document.getElementById('comment-edit-form-' + commentId);
            
            if (commentText && editForm) {
                commentText.style.display = 'block';
                editForm.style.display = 'none';
            }
        }

        /**
         * コメント編集を保存
         * @param {number} commentId 
         */
        function saveComment(commentId) {
            const editTextarea = document.getElementById('comment-edit-textarea-' + commentId);
            if (!editTextarea) {
                showCustomAlert("編集フォームが見つかりません。");
                return;
            }

            const newContent = editTextarea.value.trim();
            if (!newContent) {
                showCustomAlert("コメント内容を入力してください。");
                return;
            }

            // 保存ボタンを無効化
            const saveButton = editTextarea.closest('#comment-edit-form-' + commentId).querySelector('.save-comment-btn');
            if (saveButton) {
                saveButton.disabled = true;
                saveButton.textContent = '保存中...';
            }

            // updateComment.jspへPOST送信
            const formData = new FormData();
            formData.append('commentId', commentId);
            formData.append('newContent', newContent);

            fetch('updateComment.jsp', {
                method: 'POST',
                body: new URLSearchParams(formData)
            })
            .then(response => {
                return response.text();
            })
            .then(responseText => {
                const trimmedResponse = responseText.trim();
                if (trimmedResponse === 'SUCCESS') {
                    // 成功した場合、コメントテキストを更新して編集モードを終了
                    const commentText = document.getElementById('comment-text-' + commentId);
                    if (commentText) {
                        // HTMLエスケープして改行を<br>に変換
                        const escapedContent = newContent.replace(/&/g, '&amp;')
                                                         .replace(/</g, '&lt;')
                                                         .replace(/>/g, '&gt;')
                                                         .replace(/\n/g, '<br>');
                        commentText.innerHTML = escapedContent;
                    }
                    cancelEditComment(commentId);
                    showCustomAlert("コメントが正常に更新されました。");
                } else {
                    showCustomAlert("コメント更新中にエラーが発生しました: " + (trimmedResponse || "サーバー応答なし"));
                }
            })
            .catch(error => {
                console.error('Error updating comment:', error);
                showCustomAlert("通信エラーが発生しました。再度お試しください。");
            })
            .finally(() => {
                // 処理完了後、ボタンを元に戻す
                if (saveButton) {
                    saveButton.disabled = false;
                    saveButton.textContent = '保存';
                }
            });
        }

        /**
         * 記事削除処理
         * @param {number} postId 
         */
        function deletePost(postId) {
            showCustomConfirm(
                "この記事を本当に削除しますか？\n(記事ID: " + postId + ")",
                () => {
                    // ユーザーが「はい」を選択した場合
                    const formData = new FormData();
                    formData.append('postId', postId);
                    
                    // deletePost.jsp へ POST 送信
                    fetch('deletePost.jsp', {
                        method: 'POST',
                        body: new URLSearchParams(formData)
                    })
                    .then(response => {
                        if (!response.ok) {
                            throw new Error('Network response was not ok');
                        }
                        return response.text();
                    })
                    .then(responseText => {
                        const trimmedResponse = responseText.trim();
                        // deletePost.jspが "SUCCESS" を返すことを期待
                        if (trimmedResponse === "SUCCESS") {
                            showCustomAlert("記事が削除されました。ホームページに戻ります。");
                            setTimeout(() => {
                                window.location.href = 'kanken.jsp';
                            }, 1000);
                        } else {
                            // エラーメッセージの表示
                            showCustomAlert("記事削除中にエラーが発生しました: " + (trimmedResponse || "サーバー応答なし"));
                        }
                    })
                    .catch(error => {
                        console.error('Error deleting post:', error);
                        showCustomAlert("通信エラーが発生しました。削除できませんでした。");
                    });
                }
            );
        }

        /**
         * いいねトグル処理
         * @param {number} postId 
         */
        function toggleLike(postId) {
            <%
                if (currentUserId == null) {
            %>
            showCustomAlert("いいねするにはログインが必要です。");
            return;
            <%
                }
            %>
            
            const likeBtn = document.getElementById('likeBtn');
            const likeIcon = document.getElementById('likeIcon');
            const likeCount = document.getElementById('likeCount');
            
            // ボタンを無効化
            likeBtn.disabled = true;
            
            const formData = new FormData();
            formData.append('postId', postId);
            
            // likePost.jspへPOST送信
            fetch('likePost.jsp', {
                method: 'POST',
                body: new URLSearchParams(formData)
            })
            .then(response => {
                return response.text();
            })
            .then(responseText => {
                const trimmedResponse = responseText.trim();
                if (trimmedResponse.startsWith('SUCCESS:')) {
                    // レスポンス形式: "SUCCESS:true:5" (成功:いいね状態:いいね数)
                    const parts = trimmedResponse.split(':');
                    const isLiked = parts[1] === 'true';
                    const newCount = parseInt(parts[2]);
                    
                    // UI更新
                    likeIcon.textContent = isLiked ? '❤️' : '🤍';
                    likeCount.textContent = newCount;
                    
                    // スタイル更新
                    if (isLiked) {
                        likeBtn.style.borderColor = '#e74c3c';
                        likeBtn.style.background = '#ffe0e0';
                        likeBtn.style.color = '#e74c3c';
                    } else {
                        likeBtn.style.borderColor = '#ccc';
                        likeBtn.style.background = '#fff';
                        likeBtn.style.color = '#666';
                    }
                } else {
                    showCustomAlert("いいね処理中にエラーが発生しました: " + (trimmedResponse || "サーバー応答なし"));
                }
            })
            .catch(error => {
                console.error('Error toggling like:', error);
                showCustomAlert("通信エラーが発生しました。再度お試しください。");
            })
            .finally(() => {
                likeBtn.disabled = false;
            });
        }

        /**
         * コメント削除処理
         * @param {number} commentId 
         */
        function deleteComment(commentId) {
            showCustomConfirm(
                "このコメントを本当に削除しますか？\n(コメントID: " + commentId + ")",
                () => {
                    // ユーザーが「はい」を選択した場合
                    const formData = new FormData();
                    formData.append('commentId', commentId);
                    
                    // deleteComment.jsp へ POST 送信
                    fetch('deleteComment.jsp', {
                        method: 'POST',
                        body: new URLSearchParams(formData)
                    })
                    .then(response => {
                        if (!response.ok) {
                            throw new Error('Network response was not ok');
                        }
                        return response.text();
                    })
                    .then(responseText => {
                        const trimmedResponse = responseText.trim();
                        // deleteComment.jspが "SUCCESS" を返すことを期待
                        if (trimmedResponse === "SUCCESS") {
                            showCustomAlert("コメントが削除されました。ページを更新します。");
                            setTimeout(() => {
                                window.location.reload();
                            }, 1000);
                        } else {
                            // エラーメッセージの表示
                            showCustomAlert("コメント削除中にエラーが発生しました: " + (trimmedResponse || "サーバー応答なし"));
                        }
                    })
                    .catch(error => {
                        console.error('Error deleting comment:', error);
                        showCustomAlert("通信エラーが発生しました。削除できませんでした。");
                    });
                }
            );
        }

        function showReplyForm(commentId) {
            document.querySelectorAll('.reply-form').forEach(f => f.style.display = 'none');
            var form = document.getElementById('reply-form-' + commentId);
            if (form) form.style.display = 'block';
        }
        function submitReply(parentId) {
            var form = document.getElementById('reply-form-' + parentId);
            if (!form) return;
            var textarea = form.querySelector('textarea[name="commentContent"]');
            var content = textarea.value.trim();
            if (!content) { showCustomAlert('返信内容を入力してください。'); return; }
            var formData = new FormData(form);
            var submitBtn = form.querySelector('button[type="button"]');
            submitBtn.disabled = true;
            submitBtn.textContent = '投稿中...';
            fetch('writeComment.jsp', {
                method: 'POST',
                body: new URLSearchParams(formData)
            })
            .then(r => r.text())
            .then(txt => {
                if (txt.trim() === 'SUCCESS') {
                    showCustomAlert('返信が投稿されました。ページを更新します。');
                    setTimeout(() => window.location.reload(), 1000);
                } else {
                    showCustomAlert('返信投稿中にエラーが発生しました: ' + txt);
                }
            })
            .catch(() => showCustomAlert('通信エラーが発生しました。再度お試しください。'))
            .finally(() => { submitBtn.disabled = false; submitBtn.textContent = '返信を投稿'; });
        }
    </script>
</body>
</html>