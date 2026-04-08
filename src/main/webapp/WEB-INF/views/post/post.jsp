<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title><c:out value="${currentPost.title}"/> - 漢検ひろば</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@300;400;500&family=Noto+Serif+JP:wght@300;400&display=swap" rel="stylesheet">
<style>
/* コメントセクションの基本スタイル */
.comments-title { border-bottom: 2px solid var(--primary-color); padding-bottom: 5px; margin-bottom: 20px; }
.comment { border-bottom: 1px dashed #eee; padding-bottom: 15px; margin-bottom: 20px !important; }
.comment:last-child { border-bottom: none; }
.comment-author { color: #3b5998; }
.comment-form textarea { border: 1px solid #ccc; border-radius: 5px; }
.comment-submit { transition: background-color 0.3s; }
.comment-submit:hover:enabled { background-color: #4cae4c !important; }
.delete-comment-btn { transition: background-color 0.3s; }
.delete-comment-btn:hover { background-color: #fdd; }
.edit-comment-btn { transition: background-color 0.3s; }
.edit-comment-btn:hover { background-color: #e3f2fd; }
.save-comment-btn:hover { background-color: #4cae4c !important; }
.cancel-comment-btn:hover { background-color: #f5f5f5; }

/* カスタムモーダルのスタイル */
.modal-overlay {
    position: fixed; top: 0; left: 0; width: 100%; height: 100%;
    background: rgba(0, 0, 0, 0.6); display: flex; justify-content: center;
    align-items: center; z-index: 1000; display: none;
}
.modal-content {
    background: white; padding: 30px; border-radius: 10px;
    box-shadow: 0 5px 15px rgba(0, 0, 0, 0.3); max-width: 400px; width: 90%;
    font-family: 'Noto Sans JP', sans-serif; text-align: left;
}
.modal-btn { padding: 8px 15px; border: none; border-radius: 5px; cursor: pointer; font-weight: 500; }
.modal-btn.ok { background-color: var(--primary-color, #3b5998); color: white; }
.modal-btn.cancel { background-color: #e0e0e0; color: #333; }
</style>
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
                    <li><a href="${pageContext.request.contextPath}/member/mypage" class="nav-link" style="font-weight:bold;color:#2563eb;">マイページ</a></li>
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
            <c:if test="${param.success eq 'edited'}">
                <div style="background-color: #e8f5e9; color: #2e7d32; padding: 15px; border: 1px solid #c8e6c9; border-radius: 5px; text-align: center; margin-bottom: 20px;">
                    記事が正常に更新されました。
                </div>
            </c:if>
            <div class="post-detail">
                <article class="blog-post-detail">
                    <div class="post-header">
                        <h1 class="post-title-detail"><c:out value="${currentPost.title}" /></h1>
                        <div class="post-meta" style="display: flex; justify-content: space-between; align-items: center;">
                            <div>
                                <span class="post-date">📅 <fmt:formatDate value="${currentPost.regDate}" pattern="yyyy年MM月dd日"/></span>
                                <span class="post-category">🔖 <c:out value="${currentPost.category}"/></span>
                                <span class="post-views" style="font-size: 0.9rem; color: #888; margin-left: 10px;">👁 ${currentPost.viewCount}</span>
                                <span class="post-author" style="font-size: 0.9rem; color: #888; margin-left: 10px;">✍ <c:out value="${currentPost.userName}"/></span>
                            </div>
                            <div style="display: flex; gap: 10px; align-items: center;">
                                <button id="likeBtn" onclick="toggleLike(${currentPost.postId})" class="like-btn" style="padding: 6px 12px; border: 1px solid ${hasLiked ? '#e74c3c' : '#ccc'}; background: ${hasLiked ? '#ffe0e0' : '#fff'}; color: ${hasLiked ? '#e74c3c' : '#666'}; cursor: pointer; border-radius: 20px; font-size: 0.9rem; display: flex; align-items: center; gap: 5px;">
                                    <span id="likeIcon">${hasLiked ? '❤️' : '🤍'}</span>
                                    <span id="likeCount">${likeCount}</span>
                                </button>
                                <c:if test="${not empty sessionScope.userId and (sessionScope.userId eq currentPost.userId or sessionScope.isAdmin eq 'Y')}">
                                    <a href="${pageContext.request.contextPath}/post/edit?id=${currentPost.postId}" class="edit-post-btn" style="padding: 8px 15px; border: 1px solid #3498db; background: #fff; color: #3498db; cursor: pointer; border-radius: 5px; text-decoration: none; font-size: 0.9rem;">編集</a>
                                    <button onclick="deletePost(${currentPost.postId})" class="delete-post-btn" style="padding: 8px 15px; border: 1px solid #e74c3c; background: #fff; color: #e74c3c; cursor: pointer; border-radius: 5px; font-size: 0.9rem;">削除</button>
                                </c:if>
                            </div>
                        </div>
                    </div>
                    <div class="post-content-detail">
                        ${currentPost.content} <%-- Content might contain tags generated by summernote --%>
                    </div>
                    <div class="post-footer-detail" style="margin-top: 30px; padding-top: 20px; border-top: 1px solid #eee;">
                        <div class="post-tags">
                            <c:set var="tags" value="${currentPost.tagsArray}" />
                            <c:forEach var="tag" items="${tags}">
                                <c:if test="${not empty fn:trim(tag)}">
                                    <span class="tag"><c:out value="${fn:trim(tag)}"/></span>
                                </c:if>
                            </c:forEach>
                        </div>
                        <div class="post-navigation" style="display: flex; justify-content: space-between; margin-top: 30px;">
                            <a href="${pageContext.request.contextPath}/" class="nav-home">ホームへ</a>
                        </div>
                    </div>
                </article>
                
                <div class="comments-section" style="margin-top: 50px;">
                    <h3 class="comments-title">コメント (${fn:length(comments)}件)</h3>
                    
                    <div class="comment-list" id="commentList" style="margin-bottom: 30px;">
                        <c:choose>
                            <c:when test="${empty comments}">
                                <p id="noCommentMessage" style="text-align: center; color: #aaa; padding: 20px; border: 1px dashed #ddd; border-radius: 5px;">まだコメントがありません。</p>
                            </c:when>
                            <c:otherwise>
                                <%-- Due to strict JSTL limitations for tree structures, it is simpler to render a flat list if custom tags can't be used, or render flat for now. The previous used a complex scriptlet stack for replies. A simpler flat rendering is best without scriptlets. --%>
                                <c:forEach var="comment" items="${comments}">
                                    <div class="comment" id="comment-${comment.commentId}" style="display: flex; gap: 15px; margin-bottom: 20px; border-bottom: 1px dashed #eee; padding-bottom: 15px; margin-left: ${comment.parentId > 0 ? 32 : 0}px;">
                                        <div class="comment-avatar" style="width: 50px; height: 50px; border-radius: 50%; flex-shrink: 0; overflow: hidden; background: #ddd; display: flex; align-items: center; justify-content: center;">
                                            <c:choose>
                                                <c:when test="${not empty comment.profileImgPath}">
                                                    <img src="${comment.profileImgPath}" style="width: 100%; height: 100%; object-fit: cover;" alt="Profile" onerror="this.src='${pageContext.request.contextPath}/images/default_profile.png'">
                                                </c:when>
                                                <c:otherwise>
                                                    <img src="${pageContext.request.contextPath}/images/default_profile.png" style="width: 100%; height: 100%; object-fit: cover;" alt="Profile">
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                        <div class="comment-content" style="flex-grow: 1;">
                                            <div class="comment-header" style="margin-bottom: 5px; display: flex; justify-content: space-between; align-items: center;">
                                                <div>
                                                    <span class="comment-author" style="font-weight: bold;"><c:out value="${comment.userName}"/></span>
                                                    <span class="comment-date" style="font-size: 0.8rem; color: #888; margin-left: 10px;">
                                                        <fmt:formatDate value="${comment.regDate}" pattern="yyyy.MM.dd HH:mm"/>
                                                    </span>
                                                </div>
                                                <c:if test="${not empty sessionScope.userId and sessionScope.userId eq comment.userId}">
                                                    <div style="display: flex; gap: 5px;">
                                                        <button onclick="editComment(${comment.commentId})" class="edit-comment-btn" style="padding: 3px 8px; border: 1px solid #3498db; background: #fff; color: #3498db; cursor: pointer; border-radius: 3px; font-size: 0.8rem;">編集</button>
                                                        <button onclick="deleteComment(${comment.commentId})" class="delete-comment-btn" style="padding: 3px 8px; border: 1px solid #e74c3c; background: #fff; color: #e74c3c; cursor: pointer; border-radius: 3px; font-size: 0.8rem;">削除</button>
                                                    </div>
                                                </c:if>
                                            </div>
                                            <p class="comment-text" id="comment-text-${comment.commentId}">
                                                <c:out value="${comment.content}" />
                                            </p>
                                            <div id="comment-edit-form-${comment.commentId}" style="display: none; margin-top: 10px;">
                                                <textarea id="comment-edit-textarea-${comment.commentId}" style="width: 100%; height: 80px; padding: 8px; border: 1px solid #ccc; border-radius: 5px; font-family: inherit; resize: vertical;"><c:out value="${comment.content}" /></textarea>
                                                <div style="display: flex; gap: 5px; margin-top: 5px; justify-content: flex-end;">
                                                    <button onclick="saveComment(${comment.commentId})" class="save-comment-btn" style="padding: 5px 12px; border: 1px solid #5cb85c; background: #5cb85c; color: white; cursor: pointer; border-radius: 3px; font-size: 0.8rem;">保存</button>
                                                    <button onclick="cancelEditComment(${comment.commentId})" class="cancel-comment-btn" style="padding: 5px 12px; border: 1px solid #999; background: #fff; color: #666; cursor: pointer; border-radius: 3px; font-size: 0.8rem;">キャンセル</button>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <c:choose>
                        <c:when test="${not empty sessionScope.userId}">
                            <form id="commentForm" method="post" style="margin-bottom: 30px;">
                                <input type="hidden" name="postId" value="${currentPost.postId}">
                                <textarea name="content" placeholder="コメント内容を入力..." style="width:100%; height:80px; padding:8px; border-radius:5px; border:1px solid #ccc; font-family:inherit; resize:vertical; margin-bottom:8px;"></textarea>
                                <button type="submit" class="comment-submit" style="padding:8px 16px; background:#5cb85c; color:#fff; border:none; border-radius:5px;">コメントを投稿</button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <p style="text-align:center; color:#888; margin-bottom:30px;">コメントするにはログインが必要です。</p>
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
    
    <div id="customModal" class="modal-overlay">
        <div class="modal-content">
            <p id="modalMessage"></p>
            <div id="modalButtons" style="display:flex; justify-content: flex-end; gap: 10px; margin-top: 20px;">
                <button id="modalCancel" class="modal-btn cancel" style="display:none;">キャンセル</button>
                <button id="modalOk" class="modal-btn ok">OK</button>
            </div>
        </div>
    </div>

    <script>
        const customModal = document.getElementById('customModal');
        const modalMessage = document.getElementById('modalMessage');
        const modalOk = document.getElementById('modalOk');
        const modalCancel = document.getElementById('modalCancel');

        function showCustomAlert(message) {
            modalMessage.textContent = message;
            modalOk.textContent = 'OK';
            modalOk.onclick = () => { customModal.style.display = 'none'; };
            modalCancel.style.display = 'none'; 
            customModal.style.display = 'flex';
        }

        function showCustomConfirm(message, onConfirm) {
            modalMessage.textContent = message;
            modalOk.textContent = 'はい (削除)';
            modalOk.onclick = () => {
                customModal.style.display = 'none';
                onConfirm(); 
            };
            modalCancel.textContent = 'キャンセル';
            modalCancel.style.display = 'inline-block';
            modalCancel.onclick = () => { customModal.style.display = 'none'; };
            customModal.style.display = 'flex';
        }

        document.addEventListener('DOMContentLoaded', function() {
            const commentForm = document.getElementById('commentForm');
            if (commentForm) {
                commentForm.addEventListener('submit', function(e) {
                    e.preventDefault(); 
                    const form = e.target;
                    const formData = new FormData(form);
                    const content = formData.get('content'); 
                    
                    if (!content || content.trim() === '') {
                        showCustomAlert("コメント内容を入力してください。");
                        return;
                    }

                    const submitButton = form.querySelector('.comment-submit');
                    submitButton.disabled = true;
                    submitButton.textContent = '投稿中...';
                    
                    fetch('${pageContext.request.contextPath}/comment', { 
                        method: 'POST',
                        body: new URLSearchParams(formData) 
                    })
                    .then(response => response.text()) 
                    .then(responseText => {
                        const trimmedResponse = responseText.trim();
                        if (trimmedResponse.startsWith('OK:')) {
                            showCustomAlert("コメントが正常に投稿されました。");
                            setTimeout(() => window.location.reload(), 1000);
                        } else {
                            showCustomAlert(trimmedResponse);
                        }
                    })
                    .catch(error => {
                        console.error('Error submitting comment:', error);
                        showCustomAlert("通信エラーが発生しました。");
                    })
                    .finally(() => {
                        submitButton.disabled = false;
                        submitButton.textContent = 'コメントを投稿';
                    });
                });
            }
        });
        
        function editComment(commentId) {
            document.getElementById('comment-text-' + commentId).style.display = 'none';
            document.getElementById('comment-edit-form-' + commentId).style.display = 'block';
        }

        function cancelEditComment(commentId) {
            document.getElementById('comment-text-' + commentId).style.display = 'block';
            document.getElementById('comment-edit-form-' + commentId).style.display = 'none';
        }

        function saveComment(commentId) {
            const newContent = document.getElementById('comment-edit-textarea-' + commentId).value.trim();
            if (!newContent) {
                showCustomAlert("コメント内容を入力してください。");
                return;
            }

            const formData = new FormData();
            formData.append('commentId', commentId);
            formData.append('content', newContent);
            formData.append('action', 'update');

            // NOTE: Usually update is PUT, but many old JS implementations use POST. Use CommentController's endpoint.
            fetch('${pageContext.request.contextPath}/comment', {
                method: 'POST', // or update based on your CommentController mapped strategy
                body: new URLSearchParams(formData)
            })
            .then(response => response.text())
            .then(responseText => {
                if (responseText.trim().startsWith('OK:')) {
                    showCustomAlert("コメントが更新されました。");
                    setTimeout(() => window.location.reload(), 1000);
                } else {
                    showCustomAlert("更新エラー: " + responseText);
                }
            })
            .catch(error => window.location.reload());
        }

        function deletePost(postId) {
            showCustomConfirm("この記事を本当に削除しますか？", () => {
                const formData = new FormData();
                formData.append('postId', postId);
                fetch('${pageContext.request.contextPath}/post/delete', {
                    method: 'POST',
                    body: new URLSearchParams(formData)
                })
                .then(response => response.text())
                .then(responseText => {
                    if (responseText.trim() === "SUCCESS") {
                        showCustomAlert("記事が削除されました。");
                        setTimeout(() => window.location.href = '${pageContext.request.contextPath}/', 1000);
                    } else {
                        showCustomAlert("削除中エラー: " + responseText);
                    }
                })
                .catch(error => console.error(error));
            });
        }

        function toggleLike(postId) {
            <c:if test="${empty sessionScope.userId}">
                showCustomAlert("いいねするにはログインが必要です。");
                return;
            </c:if>
            
            const likeBtn = document.getElementById('likeBtn');
            const likeIcon = document.getElementById('likeIcon');
            const likeCount = document.getElementById('likeCount');
            likeBtn.disabled = true;
            
            const formData = new FormData();
            formData.append('postId', postId);
            
            fetch('${pageContext.request.contextPath}/post/like', {
                method: 'POST',
                body: new URLSearchParams(formData)
            })
            .then(response => response.text())
            .then(responseText => {
                const trimmedResponse = responseText.trim();
                if (trimmedResponse.startsWith('SUCCESS:')) {
                    const parts = trimmedResponse.split(':');
                    const isLiked = parts[1] === 'true';
                    const newCount = parts[2];
                    likeIcon.textContent = isLiked ? '❤️' : '🤍';
                    likeCount.textContent = newCount;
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
                    showCustomAlert("エラー: " + trimmedResponse);
                }
            })
            .finally(() => likeBtn.disabled = false);
        }

        function deleteComment(commentId) {
            showCustomConfirm("このコメントを本当に削除しますか？", () => {
                fetch('${pageContext.request.contextPath}/comment?commentId=' + commentId, {
                    method: 'DELETE'
                })
                .then(response => response.text())
                .then(responseText => {
                    if (responseText.trim().startsWith("OK:")) {
                        showCustomAlert("コメントが削除されました。");
                        setTimeout(() => window.location.reload(), 1000);
                    } else {
                        showCustomAlert("削除中エラー: " + responseText);
                    }
                });
            });
        }
    </script>
</body>
</html>
