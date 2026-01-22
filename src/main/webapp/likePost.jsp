<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.LikeDAO" %>
<%
    // 이 페이지는 AJAX 요청을 받아 게시글 좋아요를 처리하고, 결과를 응답합니다.

    // 0. 로그인 체크
    String userId = (String) session.getAttribute("userId");
    if (userId == null) {
        out.print("ERROR: Not logged in. Please login to like posts.");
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

        LikeDAO likeDAO = new LikeDAO();
        // 좋아요 토글 (있으면 취소, 없으면 추가)
        boolean isLiked = likeDAO.togglePostLike(postId, userId);
        // 업데이트된 좋아요 수 가져오기
        int likeCount = likeDAO.getPostLikeCount(postId);
        
        // 성공 응답: "SUCCESS:좋아요상태:좋아요수"
        out.print("SUCCESS:" + isLiked + ":" + likeCount);

    } catch (NumberFormatException e) {
        out.print("ERROR: Invalid post ID format.");
    } catch (Exception e) {
        e.printStackTrace();
        out.print("ERROR: Critical Database or DAO failure during like toggle. " + e.getMessage());
    }
%>

