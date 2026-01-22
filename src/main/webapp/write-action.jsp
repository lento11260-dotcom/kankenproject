<%@page import="model.PostDAO"%>
<%@page import="model.PostDTO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    request.setCharacterEncoding("UTF-8");
    
    // 0. 로그인 체크
    String userId = (String) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    
    if (userId == null) {
        // 로그인하지 않은 경우, 로그인 페이지로 리다이렉트
        response.sendRedirect("login.jsp?next=write.jsp");
        return;
    }
    
    // 1. 폼에서 보낸 데이터 받기
    String title = request.getParameter("title");
    String category = request.getParameter("category");
    String content = request.getParameter("content");
    String tags = request.getParameter("tags");
    
    // 2. 유효성 검사
    if (title == null || title.trim().isEmpty() || 
        category == null || category.trim().isEmpty() || 
        content == null || content.trim().isEmpty()) {
        response.sendRedirect("write.jsp?error=missing");
        return;
    }
    
    // 3. 데이터 정리
    title = title.trim();
    category = category.trim();
    content = content.trim();
    tags = (tags != null) ? tags.trim() : "";
    
    // 4. PostDTO 객체 생성 및 설정
    PostDTO post = new PostDTO();
    post.setUserId(userId);
    post.setUserName(userName);
    post.setTitle(title);
    post.setCategory(category);
    post.setContent(content);
    post.setTags(tags);
    
    // 5. DAO를 통해 DB에 저장
    PostDAO postDAO = new PostDAO();
    int result = postDAO.insertPost(post);
    
    // 6. 결과 처리
    if (result > 0) {
        // 성공: 작성된 게시글의 ID를 가져와서 상세 페이지로 이동
        // (시퀀스를 사용하므로 최신 게시글을 가져와야 함)
        // 간단하게 목록 페이지로 이동
        response.sendRedirect("kanken.jsp?success=posted");
    } else {
        // 실패: 에러 메시지와 함께 작성 페이지로 돌아가기
        response.sendRedirect("write.jsp?error=db");
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>投稿完了 - 漢検ひろば</title>
<link rel="stylesheet" href="css/kanken.css">
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@300;400;500&family=Noto+Serif+JP:wght@300;400&display=swap" rel="stylesheet">
</head>
<body>
    <header class="header">
        <div class="container">
            <h1 class="blog-title">漢検ひろば</h1>
        </div>
    </header>

    <main class="main-content">
        <div class="container">
            <div class="post-detail" style="text-align: center; padding-top: 50px;">
                <div class="blog-post-detail">
                    <div style="font-size: 4rem; margin-bottom: 20px;">✅</div>
                    <h2 class="post-title-detail" style="border: none; text-align: center;">記事が投稿されました！</h2>
                    
                    <div style="background: #f9f9f9; padding: 20px; border-radius: 8px; text-align: left; margin: 30px auto; border: 1px solid #ddd;">
                        <p><strong>タイトル:</strong> <%= title %></p>
                        <p><strong>カテゴリー:</strong> <%= category %></p>
                        <hr style="margin: 10px 0; border: 0; border-top: 1px dashed #ccc;">
                        <p style="color: #666; font-size: 0.9rem;">※ 現在はデータベースがないため、ホーム画面の一覧には追加されませんが、データは正常に送信されました。</p>
                    </div>

                    <a href="kanken.jsp" class="submit-btn" style="text-decoration: none; display: inline-block;">ホームに戻る</a>
                    <a href="write.jsp" class="reset-btn" style="text-decoration: none; display: inline-block; margin-left: 10px; padding: 12px 30px;">続けて書く</a>
                </div>
            </div>
        </div>
    </main>
</body>
</html>