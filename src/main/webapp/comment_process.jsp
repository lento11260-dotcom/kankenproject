<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.CommentDTO" %>
<%@ page import="model.CommentDAO" %>
<%@ page import="java.io.PrintWriter" %>
<%
    // 응답 및 요청 인코딩 설정
    request.setCharacterEncoding("UTF-8");
    response.setContentType("text/html; charset=UTF-8");
    PrintWriter script = response.getWriter();
    
    // 1. 세션에서 로그인된 사용자 정보 확인
    String userId = (String) session.getAttribute("userId");
    // [수정] CommentDAO.writeComment() 메서드에 전달할 userName도 세션에서 가져옵니다.
    String userName = (String) session.getAttribute("userName");
    
    // 로그인 상태 확인 (비로그인 사용자는 댓글 작성을 막음)
    // [수정] userId 뿐만 아니라 userName도 존재하는지 확인합니다.
    if (userId == null || userName == null) {
        script.println("<script>");
        script.println("alert('ログインが必要です。');"); // 로그인이 필요합니다.
        script.println("history.back();");
        script.println("</script>");
        return;
    }

    // 2. 폼 데이터 수신
    // postId는 게시글 식별자로, 댓글이 어느 게시글에 속하는지 알려줍니다.
    int postId = 0;
    try {
        postId = Integer.parseInt(request.getParameter("postId"));
    } catch (NumberFormatException e) {
        // postId가 없거나 잘못된 형식인 경우 오류 처리
        postId = -1; 
    }
    
    String commentContent = request.getParameter("commentContent"); // 댓글 내용
    
    // 3. 서버 측 유효성 검사
    if (postId < 1 || commentContent == null || commentContent.trim().isEmpty()) {
        script.println("<script>");
        script.println("alert('コメント内容が不足しているか、無効なリクエストです。');"); // 댓글 내용이 부족하거나 유효하지 않은 요청입니다.
        script.println("history.back();");
        script.println("</script>");
        return;
    }

    // 4. CommentDTO 객체 생성 및 데이터 설정
    CommentDTO comment = new CommentDTO();
    comment.setPostId(postId);               // 댓글이 달릴 게시글 ID
    comment.setUserId(userId);               // 댓글 작성자 ID (세션에서 가져옴)
    // [추가] DTO에도 userName을 설정하여 데이터의 일관성을 유지합니다.
    comment.setUserName(userName);
    comment.setCommentContent(commentContent); // 댓글 내용

    // 5. CommentDAO를 이용한 데이터베이스 저장 처리
    CommentDAO dao = new CommentDAO();
    // [수정] writeComment 메서드 호출 시 userName을 두 번째 인자로 전달합니다.
    int result = dao.writeComment(comment, userName);
    
    // 6. 성공/실패 처리 및 리다이렉트
    if (result > 0) {
        // 댓글 작성 성공
        script.println("<script>");
        script.println("alert('コメントが正常に投稿されました。');"); // 댓글이 정상적으로 등록되었습니다.
        // 일반적으로 댓글 작성 후 게시글 상세 페이지로 돌아갑니다.
        // 여기서는 postId를 사용하여 해당 게시글 상세 페이지로 리다이렉트합니다.
        script.println("location.href = 'view.jsp?postId=" + postId + "';"); 
        script.println("</script>");
    } else {
        // 데이터베이스 처리 실패
        script.println("<script>");
        script.println("alert('コメントの登録中にエラーが発生しました。');"); // 댓글 등록 중에 오류가 발생했습니다.
        script.println("history.back();");
        script.println("</script>");
    }
%>