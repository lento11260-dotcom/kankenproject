<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.CommentDAO" %>
<%@ page import="model.CommentDTO" %>
<%
    // このページはAJAXリクエストを処理し、結果(SUCCESS/ERROR)を返します。

    // ログインチェック (userId と userName がセッションに設定されていることを前提とする)
    String userId = (String) session.getAttribute("userId");
    // DBManager.writeComment() の第二引数として必要
    String userName = (String) session.getAttribute("userName");
    
    // ユーザー名がない場合、DB에 기본값을 넣지 않도록 일단 에러 처리. (실제 운영 환경에서는 필수)
    if (userId == null || userName == null) {
        // ログインしていない、またはユーザー情報がセッションにない場合
        out.print("ERROR: Not logged in or user name is missing in session.");
        return;
    }

    // パラメータ取得
    String postIdParam = request.getParameter("postId");
    String content = request.getParameter("commentContent");
    String parentIdParam = request.getParameter("parentId");

    if (postIdParam == null || postIdParam.isEmpty() || content == null || content.trim().isEmpty()) {
        out.print("ERROR: Missing required parameters (Post ID or Content).");
        return;
    }

    // 処理開始
    try {
        int postId = Integer.parseInt(postIdParam);
        String cleanedContent = content.trim();

        // 1. DTOの設定
        CommentDTO newComment = new CommentDTO();
        newComment.setPostId(postId);
        newComment.setUserId(userId);
        newComment.setUserName(userName); 
        newComment.setContent(cleanedContent);
        // parentId 설정 (없으면 0)
        int parentId = 0;
        if (parentIdParam != null && !parentIdParam.isEmpty()) {
            try { parentId = Integer.parseInt(parentIdParam); } catch(Exception ignore) {}
        }
        newComment.setParentId(parentId);

        // 2. DAO呼び出し (メソッド名を addComment から writeComment に修正)
        CommentDAO commentDAO = new CommentDAO();
        // ★修正点: writeComment 메소드를 호출하고 userName을 두 번째 파라미터로 전달
        int result = commentDAO.writeComment(newComment, userName);

        if (result > 0) {
            // 成功を通知 (1行以上挿入された場合)
            out.print("SUCCESS");
        } else {
            // DBへの挿入は成功したが、影響を受けた行が0行だった場合 (論理的失敗)
            out.print("ERROR: Comment insertion failed (DB operation returned 0).");
        }

    } catch (NumberFormatException e) {
        out.print("ERROR: Invalid post ID format.");
    } catch (Exception e) {
        // DBManager初期化失敗、SQL実行時エラーなど
        // 実際にはログファイルに詳細を記録해야 합니다。
        e.printStackTrace();
        out.print("ERROR: Critical Database operation failed. Details: " + e.getMessage());
    }
%>