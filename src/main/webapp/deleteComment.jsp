<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.CommentDAO" %>

<%
    // 이 페이지는 AJAX 요청을 처리하고, 결과(SUCCESS/ERROR)를 응답합니다.

    // 0. 로그인 체크 (삭제 권한 확인을 위해 필수)
    String userId = (String) session.getAttribute("userId");
    if (userId == null) {
        // ログインしていない場合
        out.print("ERROR: Not logged in. Cannot verify delete authorization.");
        return;
    }

    // 1. 파라미터 유효성 검사
    String commentIdParam = request.getParameter("commentId");

    if (commentIdParam == null || commentIdParam.isEmpty()) {
        out.print("ERROR: Missing required parameter (Comment ID).");
        return;
    }

    // 2. 데이터 준비 및 DAO 호출
    int commentId = 0;
    try {
        commentId = Integer.parseInt(commentIdParam);

        CommentDAO commentDAO = new CommentDAO();
        // ★DAO 메소드 호출: COMMENT_ID와 USER_ID를 모두 전달하여 보안 검증을 수행합니다.
        int result = commentDAO.deleteComment(commentId, userId);

        if (result > 0) {
            // 성공적으로 1개 이상의 행이 삭제됨
            out.print("SUCCESS");
        } else {
            // 삭제 실패 (해당 ID의 댓글이 없거나, USER_ID가 일치하지 않음)
            out.print("ERROR: Comment deletion failed. (ID not found or unauthorized)");
        }

    } catch (NumberFormatException e) {
        out.print("ERROR: Invalid comment ID format.");
    } catch (Exception e) {
        // DBManager 오류, SQL 오류 등 모든 예외 처리
        e.printStackTrace();
        out.print("ERROR: Critical Database or DAO failure during deletion. " + e.getMessage());
    }
%>