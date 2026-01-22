package model;

import java.util.Date;

/**
 * 좋아요 정보를 담는 데이터 전송 객체 (DTO/VO)
 */
public class LikeDTO2 {
    private int likeId;         // 좋아요 고유 ID (LIKE_ID)
    private int postId;         // 게시글 ID (POST_ID) - null 가능 (댓글 좋아요용)
    private int commentId;      // 댓글 ID (COMMENT_ID) - null 가능 (게시글 좋아요용)
    private String userId;      // 좋아요를 누른 사용자 ID (USER_ID)
    private Date regDate;       // 좋아요 등록 일자 (REG_DATE)

    public LikeDTO2() {}

    public LikeDTO2(int likeId, int postId, int commentId, String userId, Date regDate) {
        this.likeId = likeId;
        this.postId = postId;
        this.commentId = commentId;
        this.userId = userId;
        this.regDate = regDate;
    }

    // --- Getters and Setters ---

    public int getLikeId() { return likeId; }
    public void setLikeId(int likeId) { this.likeId = likeId; }

    public int getPostId() { return postId; }
    public void setPostId(int postId) { this.postId = postId; }

    public int getCommentId() { return commentId; }
    public void setCommentId(int commentId) { this.commentId = commentId; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public Date getRegDate() { return regDate; }
    public void setRegDate(Date regDate) { this.regDate = regDate; }
}

