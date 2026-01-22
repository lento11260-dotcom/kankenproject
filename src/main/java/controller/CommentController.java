package controller;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.CommentDTO;
import model.CommentDAO;

import java.io.IOException;

// 1. 서블릿 매핑: post.jsp의 fetch('/comment')와 일치하도록 설정
@WebServlet("/comment") 
public class CommentController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    private CommentDAO commentDAO;

    public CommentController() {
        super();
        this.commentDAO = new CommentDAO();
    }

    /**
     * POST 요청 처리: 새로운 댓글을 등록합니다. (댓글 등록)
     * post.jsp의 #commentForm에서 AJAX 요청을 받습니다.
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 응답 인코딩 설정
        response.setContentType("text/plain;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        
        HttpSession session = request.getSession();
        
        // 1. 사용자 인증 확인 (세션에서 userId와 userName을 가져옴)
        String userId = (String) session.getAttribute("userId");
        // DB에 저장할 사용자 이름을 세션에서 가져옵니다.
        String userName = (String) session.getAttribute("userName");
        
        if (userId == null || userName == null) {
            response.getWriter().write("FAIL: コメントを投稿するにはログインが必要です。"); // 댓글을 게시하려면 로그인이 필요합니다.
            return;
        }

        // 2. 요청 파라미터 획득
        try {
            // POST 요청에서 문자열 파라미터 인코딩 처리
            request.setCharacterEncoding("UTF-8"); 
            
            // PostId가 int로 변환 가능한지 확인 (게시글 ID)
            int postId = Integer.parseInt(request.getParameter("postId"));
            String content = request.getParameter("content"); // 댓글 내용
            
            if (content == null || content.trim().isEmpty()) {
                response.getWriter().write("FAIL: コメント内容を入力してください。"); // 댓글 내용을 입력해주세요.
                return;
            }
            
            // 3. Comment 객체 생성
            CommentDTO comment = new CommentDTO();
            comment.setPostId(postId);
            comment.setUserId(userId);
            // comment.setUserName(userName); // DTO에 userName을 저장하지 않고, DAO 메서드로 직접 전달합니다.
            comment.setCommentContent(content.trim()); // DTO 필드명에 맞게 setCommentContent 사용 가정
            
            // 4. 데이터베이스 저장: DAO의 writeComment 메서드와 일치하도록 수정
            // DAO는 성공 시 1, 실패 시 0을 반환합니다.
            int result = commentDAO.writeComment(comment, userName);
            
            // 5. 응답 전송
            if (result > 0) {
                response.getWriter().write("OK: コメントが正常に投稿されました。"); // 댓글이 정상적으로 게시되었습니다.
            } else {
                response.getWriter().write("FAIL: データベースへの保存中にエラーが発生しました。"); // 데이터베이스 저장 중 오류가 발생했습니다.
            }
            
        } catch (NumberFormatException e) {
            response.getWriter().write("FAIL: 記事IDが不正です。"); // 게시글 ID가 유효하지 않습니다.
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("FAIL: サーバーエラーが発生しました。"); // 서버 오류가 발생했습니다.
        }
    }

    /**
     * DELETE 요청 처리: 기존 댓글을 삭제합니다. (댓글 삭제)
     */
    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 응답 인코딩 설정
        response.setContentType("text/plain;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession();
        String currentUserId = (String) session.getAttribute("userId");
        
        // 1. 사용자 인증 확인
        if (currentUserId == null) {
            response.getWriter().write("FAIL: コメントを削除するにはログインが必要です。"); // 댓글을 삭제하려면 로그인이 필요합니다.
            return;
        }

        // 2. 요청 파라미터 획득
        try {
            // DELETE 요청의 파라미터는 쿼리 스트링으로 전송됩니다.
            
            int commentId = Integer.parseInt(request.getParameter("commentId"));
            
            // 3. 데이터베이스에서 삭제: DAO의 deleteComment 메서드와 일치하도록 수정
            // DAO는 성공 시 1, 실패 시 0을 반환합니다.
            int result = commentDAO.deleteComment(commentId, currentUserId);
            
            // 4. 응답 전송
            if (result > 0) {
                response.getWriter().write("OK: コメントが正常に削除されました。"); // 댓글이 정상적으로 삭제되었습니다.
            } else {
                // 삭제 실패 (해당 ID의 댓글이 없거나, 사용자 ID가 일치하지 않아 삭제되지 않은 경우)
                response.getWriter().write("FAIL: 削除に失敗しました。該当コメントがないか、削除権限がありません。"); // 삭제에 실패했습니다. 해당 댓글이 없거나, 삭제 권한이 없습니다.
            }

        } catch (NumberFormatException e) {
            response.getWriter().write("FAIL: コメントIDが不正です。"); // 댓글 ID가 유효하지 않습니다.
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("FAIL: サーバーエラーが発生しました。"); // 서버 오류가 발생했습니다.
        }
    }
    
    /**
     * GET 요청 처리: 지원하지 않음을 명시적으로 알립니다.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setStatus(HttpServletResponse.SC_METHOD_NOT_ALLOWED); // 405 Method Not Allowed
        response.getWriter().write("FAIL: GETリクエストはサポートされていません。"); // GET 요청은 지원되지 않습니다.
    }
}