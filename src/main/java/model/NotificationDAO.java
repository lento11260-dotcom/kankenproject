package model;
import java.sql.*;
import java.util.*;
public class NotificationDAO {
    public void createNotification(String userId, String message, String link) {
        String sql = "INSERT INTO notifications (notification_id, user_id, message, created_at, is_read, link) VALUES (notifications_seq.NEXTVAL, ?, ?, SYSTIMESTAMP, 'N', ?)";
        try (Connection conn = DBManager.getInstance().getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, userId);
            pstmt.setString(2, message);
            pstmt.setString(3, link);
            pstmt.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
    }
    public List<NotificationDTO> getNotifications(String userId) {
        List<NotificationDTO> list = new ArrayList<>();
        String sql = "SELECT * FROM notifications WHERE user_id = ? ORDER BY created_at DESC";
        try (Connection conn = DBManager.getInstance().getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, userId);
            ResultSet rs = pstmt.executeQuery();
            while (rs.next()) {
                NotificationDTO n = new NotificationDTO();
                n.setNotificationId(rs.getInt("notification_id"));
                n.setUserId(rs.getString("user_id"));
                n.setMessage(rs.getString("message"));
                n.setCreatedAt(rs.getTimestamp("created_at"));
                n.setIsRead(rs.getString("is_read"));
                n.setLink(rs.getString("link"));
                list.add(n);
            }
        } catch (SQLException e) { e.printStackTrace(); }
        return list;
    }
    public void markAsRead(int notificationId) {
        String sql = "UPDATE notifications SET is_read = 'Y' WHERE notification_id = ?";
        try (Connection conn = DBManager.getInstance().getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, notificationId);
            pstmt.executeUpdate();
        } catch (SQLException e) { e.printStackTrace(); }
    }
}
