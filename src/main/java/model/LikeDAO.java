package model;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * LIKES 테이블에 접근하여 데이터를 처리하는 DAO
 */
public class LikeDAO {

    // DB 리소스 해제 유틸리티
    private void closeResources(ResultSet rs, PreparedStatement pstmt, Connection conn) {
        try {
            if (rs != null) rs.close();
            if (pstmt != null) pstmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            System.err.println("Error closing DB resources: " + e.getMessage());
            e.printStackTrace();
        }
    }

    /**
     * 게시글에 좋아요를 추가합니다.
     * @param postId 게시글 ID
     * @param userId 좋아요를 누른 사용자 ID
     * @return 성공 여부 (1: 성공, 0: 실패 또는 이미 좋아요한 경우)
     */
    public int addPostLike(int postId, String userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        // 이미 좋아요를 눌렀는지 확인
        if (hasPostLike(postId, userId)) {
            return 0; // 이미 좋아요한 경우
        }

        // 시퀀스(likes_seq)를 사용하여 LIKE_ID를 자동 생성
        String sql = "INSERT INTO LIKES (LIKE_ID, POST_ID, COMMENT_ID, USER_ID, REG_DATE) " +
                     "VALUES (likes_seq.NEXTVAL, ?, NULL, ?, SYSDATE)";

        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false);
            
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            pstmt.setString(2, userId);
            
            result = pstmt.executeUpdate();
            
            if (result > 0) {
                conn.commit();
            } else {
                conn.rollback();
            }

        } catch (Exception e) {
            System.err.println("Error adding post like");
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
     * 게시글 좋아요를 취소합니다.
     * @param postId 게시글 ID
     * @param userId 좋아요를 취소할 사용자 ID
     * @return 성공 여부 (1: 성공, 0: 실패)
     */
    public int removePostLike(int postId, String userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        String sql = "DELETE FROM LIKES WHERE POST_ID = ? AND USER_ID = ? AND COMMENT_ID IS NULL";

        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false);
            
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            pstmt.setString(2, userId);

            result = pstmt.executeUpdate();
            
            if (result > 0) {
                conn.commit();
            } else {
                conn.rollback();
            }

        } catch (Exception e) {
            System.err.println("Error removing post like");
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
     * 특정 게시글의 좋아요 수를 조회합니다.
     * @param postId 게시글 ID
     * @return 좋아요 수
     */
    public int getPostLikeCount(int postId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;

        String sql = "SELECT COUNT(*) as like_count FROM LIKES WHERE POST_ID = ? AND COMMENT_ID IS NULL";

        try {
            conn = DBManager.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                count = rs.getInt("like_count");
            }
        } catch (Exception e) {
            System.err.println("Error getting post like count for post ID " + postId);
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return count;
    }

    /**
     * 사용자가 특정 게시글에 좋아요를 눌렀는지 확인합니다.
     * @param postId 게시글 ID
     * @param userId 사용자 ID
     * @return 좋아요를 눌렀으면 true, 아니면 false
     */
    public boolean hasPostLike(int postId, String userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean hasLike = false;

        String sql = "SELECT COUNT(*) as count FROM LIKES WHERE POST_ID = ? AND USER_ID = ? AND COMMENT_ID IS NULL";

        try {
            conn = DBManager.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            pstmt.setString(2, userId);
            rs = pstmt.executeQuery();

            if (rs.next() && rs.getInt("count") > 0) {
                hasLike = true;
            }
        } catch (Exception e) {
            System.err.println("Error checking post like for post ID " + postId);
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return hasLike;
    }

    /**
     * 게시글 좋아요를 토글합니다. (좋아요가 있으면 취소, 없으면 추가)
     * @param postId 게시글 ID
     * @param userId 사용자 ID
     * @return 좋아요 상태 (true: 좋아요 추가됨, false: 좋아요 취소됨)
     */
    public boolean togglePostLike(int postId, String userId) {
        if (hasPostLike(postId, userId)) {
            removePostLike(postId, userId);
            return false; // 좋아요 취소됨
        } else {
            addPostLike(postId, userId);
            return true; // 좋아요 추가됨
        }
    }
}

