<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.PostDAO" %>
<%
    // 이 페이지는 AJAX 요청을 받아 게시글 삭제를 처리하고, 결과(SUCCESS/ERROR)를 응답합니다.

    // 0. 로그인 체크 (삭제 권한 확인을 위해 필수)
    String userId = (String) session.getAttribute("userId");
    if (userId == null) {
        // 로그인하지 않은 경우
        out.print("ERROR: Not logged in. Cannot verify delete authorization.");
        return;
    }

    // 1. 파라미터 유효성 검사
    String postIdParam = request.getParameter("postId");

    if (postIdParam == null || postIdParam.isEmpty()) {
        out.print("ERROR: Missing required parameter (Post ID).");
        return;
    }
    
    // 2. 데이터 준비 및 DAO 호출
    int postId = 0;
    try {
        postId = Integer.parseInt(postIdParam);

        PostDAO postDAO = new PostDAO();
        // ★DAO 메소드 호출: POST_ID와 USER_ID를 모두 전달하여 보안 검증을 수행합니다.
        int result = postDAO.deletePost(postId, userId);

        if (result > 0) {
            // 성공적으로 1개 이상의 행이 삭제됨
            out.print("SUCCESS");
        } else {
            // 삭제 실패 (해당 ID의 게시글이 없거나, USER_ID가 일치하지 않음)
            out.print("ERROR: Post deletion failed. (ID not found or unauthorized)");
        }

    } catch (NumberFormatException e) {
        out.print("ERROR: Invalid post ID format.");
    } catch (Exception e) {
        // DBManager 오류, SQL 오류 등 모든 예외 처리
        e.printStackTrace();
        out.print("ERROR: Critical Database or DAO failure during deletion. " + e.getMessage());
    }
%>

