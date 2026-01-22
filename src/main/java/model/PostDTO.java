package model;

import java.util.Date;

/**
 * 게시글 정보를 담는 데이터 전송 객체 (DTO/VO)
 */
public class PostDTO {
    private int postId;         // 게시글 고유 ID (POST_ID)
    private String userId;      // 게시글 작성자 ID (USER_ID)
    private String userName;    // 게시글 작성자 이름 (USER_NAME)
    private String title;       // 게시글 제목 (TITLE)
    private String category;    // 카테고리 (CATEGORY)
    private String content;     // 게시글 내용 (CONTENT)
    private Date regDate;       // 게시글 작성 일자 (REG_DATE)
    private Date modDate;       // 게시글 수정 일자 (MOD_DATE)
    private int viewCount;      // 조회수 (VIEW_COUNT)
    private String tags;        // 태그 (TAGS) - 쉼표로 구분된 문자열

    public PostDTO() {}

    public PostDTO(int postId, String userId, String userName, String title, 
                   String category, String content, Date regDate, Date modDate, 
                   int viewCount, String tags) {
        this.postId = postId;
        this.userId = userId;
        this.userName = userName;
        this.title = title;
        this.category = category;
        this.content = content;
        this.regDate = regDate;
        this.modDate = modDate;
        this.viewCount = viewCount;
        this.tags = tags;
    }

    // --- Getters and Setters ---

    public int getPostId() { return postId; }
    public void setPostId(int postId) { this.postId = postId; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public Date getRegDate() { return regDate; }
    public void setRegDate(Date regDate) { this.regDate = regDate; }

    public Date getModDate() { return modDate; }
    public void setModDate(Date modDate) { this.modDate = modDate; }

    public int getViewCount() { return viewCount; }
    public void setViewCount(int viewCount) { this.viewCount = viewCount; }

    public String getTags() { return tags; }
    public void setTags(String tags) { this.tags = tags; }
    
    /**
     * 태그를 배열로 반환합니다.
     * @return 태그 배열 (태그가 없으면 빈 배열)
     */
    public String[] getTagsArray() {
        if (tags == null || tags.trim().isEmpty()) {
            return new String[0];
        }
        return tags.split(",");
    }
    
    /**
     * 태그 배열을 설정합니다.
     * @param tagArray 태그 배열
     */
    public void setTagsArray(String[] tagArray) {
        if (tagArray == null || tagArray.length == 0) {
            this.tags = "";
        } else {
            this.tags = String.join(",", tagArray);
        }
    }
}

