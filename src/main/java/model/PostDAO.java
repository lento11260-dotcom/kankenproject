package model;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * POSTS 테이블에 접근하여 데이터를 처리하는 DAO
 */
public class PostDAO {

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
     * 모든 게시글을 조회합니다. (최신순)
     * @return 게시글 목록
     */
    public List<PostDTO> getAllPosts() {
        return getPostsByCategory(null);
    }

    /**
     * 카테고리별 게시글을 조회합니다.
     * @param category 카테고리 (null이면 전체 조회)
     * @return 게시글 목록 (최신순)
     */
    public List<PostDTO> getPostsByCategory(String category) {
        List<PostDTO> posts = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql;
        if (category == null || category.isEmpty()) {
            sql = "SELECT POST_ID, USER_ID, USER_NAME, TITLE, CATEGORY, "
            		+ "CONTENT, REG_DATE, MOD_DATE, VIEW_COUNT, TAGS " +
                  "FROM POSTS ORDER BY REG_DATE DESC";
        } else {
            sql = "SELECT POST_ID, USER_ID, USER_NAME, TITLE, CATEGORY, CONTENT, REG_DATE, MOD_DATE, VIEW_COUNT, TAGS " +
                  "FROM POSTS WHERE CATEGORY = ? ORDER BY REG_DATE DESC";
        }

        try {
            if (DBManager.getInstance() == null) {
                System.err.println("DBManager is not initialized or implemented.");
                return posts;
            }
            conn = DBManager.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            
            if (category != null && !category.isEmpty()) {
                pstmt.setString(1, category);
            }
            
            rs = pstmt.executeQuery();

            while (rs.next()) {
                PostDTO post = new PostDTO(
                    rs.getInt("POST_ID"),
                    rs.getString("USER_ID"),
                    rs.getString("USER_NAME"),
                    rs.getString("TITLE"),
                    rs.getString("CATEGORY"),
                    rs.getString("CONTENT"),
                    rs.getDate("REG_DATE"),
                    rs.getDate("MOD_DATE"),
                    rs.getInt("VIEW_COUNT"),
                    rs.getString("TAGS")
                );
                posts.add(post);
            }
        } catch (Exception e) {
            System.err.println("Error fetching posts");
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return posts;
    }

    /**
     * 특정 게시글을 ID로 조회합니다.
     * @param postId 게시글 ID
     * @return 게시글 객체 (없으면 null)
     */
    public PostDTO getPostById(int postId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        PostDTO post = null;

        String sql = "SELECT POST_ID, USER_ID, USER_NAME, TITLE, CATEGORY, CONTENT, REG_DATE, MOD_DATE, VIEW_COUNT, TAGS " +
                     "FROM POSTS WHERE POST_ID = ?";

        try {
            conn = DBManager.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            rs = pstmt.executeQuery();

            if (rs.next()) {
                post = new PostDTO(
                    rs.getInt("POST_ID"),
                    rs.getString("USER_ID"),
                    rs.getString("USER_NAME"),
                    rs.getString("TITLE"),
                    rs.getString("CATEGORY"),
                    rs.getString("CONTENT"),
                    rs.getDate("REG_DATE"),
                    rs.getDate("MOD_DATE"),
                    rs.getInt("VIEW_COUNT"),
                    rs.getString("TAGS")
                );
            }
        } catch (Exception e) {
            System.err.println("Error fetching post ID " + postId);
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return post;
    }

    /**
     * 새로운 게시글을 등록합니다.
     * @param post 등록할 게시글 객체
     * @return 성공 여부 (1: 성공, 0: 실패)
     */
    public int insertPost(PostDTO post) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        // 시퀀스(posts_seq)를 사용하여 POST_ID를 자동 생성 (Oracle 기준)
        String sql = "INSERT INTO POSTS (POST_ID, USER_ID, USER_NAME, TITLE, CATEGORY, "
        		+ "CONTENT, REG_DATE, MOD_DATE, VIEW_COUNT, TAGS) " 
        		+"VALUES (posts_seq.NEXTVAL, ?, ?, ?, ?, ?, SYSDATE, SYSDATE, 0, ?)";

        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false);
            
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, post.getUserId());
            pstmt.setString(2, post.getUserName());
            pstmt.setString(3, post.getTitle());
            pstmt.setString(4, post.getCategory());
            pstmt.setString(5, post.getContent());
            pstmt.setString(6, post.getTags() != null ? post.getTags() : "");
            
            result = pstmt.executeUpdate();
            
            if (result > 0) {
                conn.commit();
            } else {
                conn.rollback();
            }

        } catch (Exception e) {
            System.err.println("Error inserting post");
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
     * 게시글을 수정합니다. (작성자 본인만 사용 가능)
     * @param postId 수정할 게시글 ID
     * @param userId 수정을 요청한 사용자 ID (보안 검증용)
     * @param title 새로운 제목
     * @param category 새로운 카테고리
     * @param content 새로운 내용
     * @param tags 새로운 태그
     * @return 성공 여부 (1: 성공, 0: 실패)
     */
    public int updatePost(int postId, String userId, String title, String category, String content, String tags) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        // POST_ID와 USER_ID가 모두 일치하는 경우에만 수정
        String sql = "UPDATE POSTS SET TITLE = ?, CATEGORY = ?, CONTENT = ?, MOD_DATE = SYSDATE, TAGS = ? " +
                     "WHERE POST_ID = ? AND USER_ID = ?";

        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false);
            
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, title);
            pstmt.setString(2, category);
            pstmt.setString(3, content);
            pstmt.setString(4, tags != null ? tags : "");
            pstmt.setInt(5, postId);
            pstmt.setString(6, userId);

            result = pstmt.executeUpdate();
            
            if (result > 0) {
                conn.commit();
            } else {
                conn.rollback();
            }

        } catch (Exception e) {
            System.err.println("Error updating post ID " + postId);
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
     * 게시글을 삭제합니다.
     * @param postId 삭제할 게시글 ID
     * @param userId 삭제를 요청한 사용자 ID (보안 검증용)
     * @return 성공 여부 (1: 성공, 0: 실패)
     */
    public int deletePost(int postId, String userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        // POST_ID와 USER_ID가 모두 일치하는 경우에만 삭제 (보안 강화)
        String sql = "DELETE FROM POSTS WHERE POST_ID = ? AND USER_ID = ?";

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
            System.err.println("Error deleting post ID " + postId);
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
     * 관리자 권한으로 게시글을 삭제합니다. (작성자 검증 없이 삭제)
     * @param postId 삭제할 게시글 ID
     * @return 성공 여부 (true/false)
     */
    public boolean deletePostAdmin(int postId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        boolean success = false;
        String sql = "DELETE FROM POSTS WHERE POST_ID = ?";
        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false);
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);
            int result = pstmt.executeUpdate();
            if (result > 0) {
                conn.commit();
                success = true;
            } else {
                conn.rollback();
            }
        } catch (Exception e) {
            System.err.println("Error deleting post by admin ID " + postId);
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
        } finally {
            closeResources(null, pstmt, conn);
        }
        return success;
    }

    /**
     * 게시글 조회수를 증가시킵니다.
     * @param postId 게시글 ID
     * @return 성공 여부
     */
    public int incrementViewCount(int postId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        int result = 0;

        String sql = "UPDATE POSTS SET VIEW_COUNT = VIEW_COUNT + 1 WHERE POST_ID = ?";

        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false);
            
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, postId);

            result = pstmt.executeUpdate();
            
            if (result > 0) {
                conn.commit();
            } else {
                conn.rollback();
            }

        } catch (Exception e) {
            System.err.println("Error incrementing view count for post ID " + postId);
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
     * 검색어로 게시글을 검색합니다.
     * @param keyword 검색어
     * @return 검색된 게시글 목록
     */
    public List<PostDTO> searchPosts(String keyword) {
        List<PostDTO> posts = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;

        String sql = "SELECT POST_ID, USER_ID, USER_NAME, TITLE, CATEGORY, CONTENT, REG_DATE, MOD_DATE, VIEW_COUNT, TAGS " +
                     "FROM POSTS WHERE TITLE LIKE ? OR CONTENT LIKE ? ORDER BY REG_DATE DESC";

        try {
            conn = DBManager.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            String searchPattern = "%" + keyword + "%";
            pstmt.setString(1, searchPattern);
            pstmt.setString(2, searchPattern);
            
            rs = pstmt.executeQuery();

            while (rs.next()) {
                PostDTO post = new PostDTO(
                    rs.getInt("POST_ID"),
                    rs.getString("USER_ID"),
                    rs.getString("USER_NAME"),
                    rs.getString("TITLE"),
                    rs.getString("CATEGORY"),
                    rs.getString("CONTENT"),
                    rs.getDate("REG_DATE"),
                    rs.getDate("MOD_DATE"),
                    rs.getInt("VIEW_COUNT"),
                    rs.getString("TAGS")
                );
                posts.add(post);
            }
        } catch (Exception e) {
            System.err.println("Error searching posts with keyword: " + keyword);
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return posts;
    }
}
