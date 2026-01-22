package model;
import java.sql.Timestamp;
public class NotificationDTO {
    private int notificationId;
    private String userId;
    private String message;
    private Timestamp createdAt;
    private String isRead;
    private String link;
    public int getNotificationId() { return notificationId; }
    public void setNotificationId(int notificationId) { this.notificationId = notificationId; }
    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
    public String getIsRead() { return isRead; }
    public void setIsRead(String isRead) { this.isRead = isRead; }
    public String getLink() { return link; }
    public void setLink(String link) { this.link = link; }
}
