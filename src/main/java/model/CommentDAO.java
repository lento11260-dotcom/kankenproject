package model;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * COMMENTS 테이블에 접근하여 데이터를 처리하는 DAO
 * (DBManager.java와 CommentDTO.java가 올바르게 설정되어 있다고 가정합니다.)
 */
public class CommentDAO {

    // DB 리소스 해제 유틸리티
    private void closeResources(ResultSet rs, PreparedStatement pstmt, Connection conn) {
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            // conn.close()는 Connection Pool을 사용하는 경우 Pool로 반납됩니다.
            if (conn != null) conn.close(); 
        } catch (SQLException e) {
            System.err.println("Error closing DB resources: " + e.getMessage());
            e.printStackTrace();
        }
    }

    /**
     * 특정 게시물에 달린 모든 댓글을 조회합니다.
     * @param postId 댓글을 조회할 게시물 ID
     * @return 해당 게시물의 댓글 목록 (최신순)
     */
    public List<CommentDTO> getCommentsByPostId(int postId) {
        List<CommentDTO> comments = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        // parent_id도 함께 조회, 최신순 정렬, 사용자 테이블 조인으로 프로필 이미지 가져오기
        String sql = "SELECT c.COMMENT_ID, c.POST_ID, c.USER_ID, c.USER_NAME, c.CONTENT, c.REG_DATE, NVL(c.PARENT_ID, 0) AS PARENT_ID, u.PROFILE_IMG_PATH " +
                     "FROM COMMENTS c LEFT JOIN USERS u ON c.USER_ID = u.USER_ID " +
                     "WHERE c.POST_ID = ? ORDER BY c.REG_DATE ASC, c.COMMENT_ID ASC";

        try {
            if (DBManager.getInstance() == null) {
                System.err.println("DBManager is not initialized or implemented.");
                return comments;
            }
            conn = DBManager.getInstance().getConnection();

            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            rs = pstmt.executeQuery();

            while (rs.next()) {
                CommentDTO comment = new CommentDTO(
                    rs.getInt("COMMENT_ID"),
                    rs.getInt("POST_ID"),
                    rs.getString("USER_ID"),
                    rs.getString("USER_NAME"),
                    rs.getString("CONTENT"),
                    rs.getDate("REG_DATE"),
                    rs.getInt("PARENT_ID")
                );
                comment.setProfileImgPath(rs.getString("PROFILE_IMG_PATH"));
                comments.add(comment);
            }
        } catch (Exception e) {
            System.err.println("Error fetching comments for post ID " + postId);
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return comments;
    }

    /**
     * 새로운 댓글을 등록합니다.
     * @param comment 등록할 댓글 객체 (POST_ID, USER_ID, CONTENT 필수)
     * @param userName 댓글 작성자의 이름 (세션에서 가져옴)
     * @return 성공 여부 (1: 성공, 0: 실패)
     */
    public int writeComment(CommentDTO comment, String userName) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;
        String sql = "INSERT INTO COMMENTS (COMMENT_ID, POST_ID, USER_ID, USER_NAME, CONTENT, REG_DATE, PARENT_ID) " +
                     "VALUES (comments_seq.NEXTVAL, ?, ?, ?, ?, SYSDATE, ?)";
        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false); 
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, comment.getPostId());
            pstmt.setString(2, comment.getUserId());
            pstmt.setString(3, userName); 
            pstmt.setString(4, comment.getCommentContent()); 
            pstmt.setInt(5, comment.getParentId());
            result = pstmt.executeUpdate();
            if (result > 0) {
                // 대댓글 알림 로직 추가
                if (comment.getParentId() != 0) {
                    // 부모 댓글 작성자 조회
                    String parentUserId = null;
                    String parentSql = "SELECT USER_ID FROM COMMENTS WHERE COMMENT_ID = ?";
                    try (PreparedStatement parentPstmt = conn.prepareStatement(parentSql)) {
                        parentPstmt.setInt(1, comment.getParentId());
                        ResultSet rs = parentPstmt.executeQuery();
                        if (rs.next()) {
                            parentUserId = rs.getString("USER_ID");
                        }
                        rs.close();
                    }
                    // 본인에게는 알림 보내지 않음
                    if (parentUserId != null && !parentUserId.equals(comment.getUserId())) {
                        NotificationDAO notificationDAO = new NotificationDAO();
                        String msg = userName + "님이 회원님의 댓글에 답글을 남겼습니다.";
                        String link = "post.jsp?id=" + comment.getPostId() + "#comment-" + comment.getParentId();
                        notificationDAO.createNotification(parentUserId, msg, link);
                    }
                }
                conn.commit(); 
            } else {
                conn.rollback();
            }
        } catch (Exception e) {
            System.err.println("Error inserting comment for post ID " + comment.getPostId());
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback(); // 오류 시 롤백
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        } finally {
            closeResources(null, pstmt, conn);
        }
        return result; 
    }
    
    /**
     * 댓글을 삭제합니다.
     * @param commentId 삭제할 댓글 ID
     * @param userId 삭제를 요청한 사용자 ID (보안 검증용)
     * @return 성공 여부 (1: 성공, 0: 실패)
     */
    public int deleteComment(int commentId, String userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        // COMMENT_ID와 USER_ID가 모두 일치하는 경우에만 삭제 (보안 강화)
        String sql = "DELETE FROM COMMENTS WHERE COMMENT_ID = ? AND USER_ID = ?";

        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false);
            
            pstmt = conn.prepareStatement(sql);
            
            pstmt.setInt(1, commentId);
            pstmt.setString(2, userId);

            result = pstmt.executeUpdate();
            
            if (result > 0) {
                conn.commit();
            } else {
                conn.rollback();
            }

        } catch (Exception e) {
            System.err.println("Error deleting comment ID " + commentId);
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        } finally {
            closeResources(null, pstmt, conn);
        }
        return result; 
    }

    /**
     * 댓글을 수정합니다. (작성자 본인만 사용 가능)
     * @param commentId 수정할 댓글 ID
     * @param userId 수정을 요청한 사용자 ID (보안 검증용)
     * @param newContent 새로운 댓글 내용
     * @return 성공 여부 (1: 성공, 0: 실패)
     */
    public int updateComment(int commentId, String userId, String newContent) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        // COMMENT_ID와 USER_ID가 모두 일치하는 경우에만 CONTENT를 수정하고 REG_DATE를 SYSDATE로 업데이트
        // REG_DATE를 업데이트하여 수정 시간을 반영합니다.
        String sql = "UPDATE COMMENTS SET CONTENT = ?, REG_DATE = SYSDATE WHERE COMMENT_ID = ? AND USER_ID = ?";

        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false);
            
            pstmt = conn.prepareStatement(sql);
            
            pstmt.setString(1, newContent);
            pstmt.setInt(2, commentId);
            pstmt.setString(3, userId);

            result = pstmt.executeUpdate();
            
            if (result > 0) {
                conn.commit();
            } else {
                conn.rollback();
            }

        } catch (Exception e) {
            System.err.println("Error updating comment ID " + commentId);
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
        } finally {
            closeResources(null, pstmt, conn);
        }
        return result; // 수정된 행의 개수 반환 (0 또는 1)
    }
}