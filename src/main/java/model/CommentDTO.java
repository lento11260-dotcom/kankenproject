package model;

import java.util.Date;

/**
 * 댓글 정보를 담는 데이터 전송 객체 (DTO/VO)
 * - CommentController와 CommentDAO에서 'CommentContent' 이름으로 접근하는 메서드를 추가하여 호환성을 확보했습니다.
 */
public class CommentDTO {
    private int commentId;      // 댓글 고유 ID (COMMENT_ID)
    private int postId;         // 게시물 ID (POST_ID)
    private String userId;      // 댓글 작성자 ID (USER_ID)
    private String userName;    // 댓글 작성자 이름 (USER_NAME)
    private String content;     // 댓글 내용 (CONTENT) - DB 컬럼명과 일치
    private Date regDate;       // 댓글 작성 일자 (REG_DATE)
    private int parentId; // 대댓글의 부모 댓글 ID (최상위 댓글은 0 또는 -1)
    private String profileImgPath; // 댓글 작성자의 프로필 이미지 경로

    public CommentDTO() {}

    public CommentDTO(int commentId, int postId, String userId, String userName, String content, Date regDate, int parentId) {
        this.commentId = commentId;
        this.postId = postId;
        this.userId = userId;
        this.userName = userName;
        this.content = content;
        this.regDate = regDate;
        this.parentId = parentId;
    }

    // --- Standard Getters and Setters ---

    public int getCommentId() { return commentId; }
    public void setCommentId(int commentId) { this.commentId = commentId; }

    public int getPostId() { return postId; }
    public void setPostId(int postId) { this.postId = postId; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public Date getRegDate() { return regDate; }
    public void setRegDate(Date regDate) { this.regDate = regDate; }

    public int getParentId() { return parentId; }
    public void setParentId(int parentId) { this.parentId = parentId; }

    public String getProfileImgPath() { return profileImgPath; }
    public void setProfileImgPath(String profileImgPath) { this.profileImgPath = profileImgPath; }

    /**
     * 댓글 내용을 반환합니다. (DB 컬럼명 'content' 기준)
     */
    public String getContent() { return content; }
    /**
     * 댓글 내용을 설정합니다. (DB 컬럼명 'content' 기준)
     */
    public void setContent(String content) { this.content = content; }
    
    // --- CommentController 및 CommentDAO 호환을 위한 메서드 추가 ---
    
    /**
     * 댓글 내용을 반환합니다. (CommentDAO, Controller에서 사용하기 위한 별칭)
     * @return 댓글 내용
     */
    public String getCommentContent() { 
        return this.content; 
    }
    
    /**
     * 댓글 내용을 설정합니다. (CommentDAO, Controller에서 사용하기 위한 별칭)
     * @param commentContent 댓글 내용
     */
    public void setCommentContent(String commentContent) { 
        this.content = commentContent; 
    }
}