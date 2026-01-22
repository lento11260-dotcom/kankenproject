package model;

import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.Date;

// 방문 통계를 관리하는 DAO
public class VisitDAO {

    private final SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    
    // DB 리소스 해제 유틸리티
    private void closeResources(ResultSet rs, Statement stmt, Connection conn) {
        try {
            if (rs != null) rs.close();
            if (stmt != null) stmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    /**
     * 페이지 로드 시 호출되어 방문자 수를 1 증가시키고 통계를 업데이트합니다.
     * @return 성공 여부 (true/false)
     */
    public synchronized boolean recordVisit() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBManager.getInstance().getConnection();
            conn.setAutoCommit(false); // 트랜잭션 시작

            // 1. Total Visits 증가
            String updateTotal = "UPDATE SITE_STATS SET stat_value = stat_value + 1 WHERE stat_name = 'total_visits'";
            pstmt = conn.prepareStatement(updateTotal);
            pstmt.executeUpdate();
            pstmt.close();

            // 2. Daily Visits 처리 (오늘 날짜 확인)
            String selectDaily = "SELECT stat_value, last_updated FROM SITE_STATS WHERE stat_name = 'daily_visits'";
            pstmt = conn.prepareStatement(selectDaily);
            rs = pstmt.executeQuery();
            
            String today = dateFormat.format(new Date());
            
            if (rs.next()) {
                Date lastUpdatedDate = rs.getDate("last_updated");
                String lastUpdated = (lastUpdatedDate != null) ? dateFormat.format(lastUpdatedDate) : "";

                // 날짜가 바뀌었으면 (즉, 어제 방문 기록이면) 일일 카운트를 1로 리셋
                if (!today.equals(lastUpdated)) {
                    String resetDaily = "UPDATE SITE_STATS SET stat_value = 1, last_updated = SYSDATE WHERE stat_name = 'daily_visits'";
                    pstmt.close();
                    pstmt = conn.prepareStatement(resetDaily);
                    pstmt.executeUpdate();
                } else {
                    // 같은 날이면 일일 카운트만 1 증가
                    String updateDaily = "UPDATE SITE_STATS SET stat_value = stat_value + 1 WHERE stat_name = 'daily_visits'";
                    pstmt.close();
                    pstmt = conn.prepareStatement(updateDaily);
                    pstmt.executeUpdate();
                }
            } else {
                // 'daily_visits' 레코드가 없는 경우 (최초 사용 시)
                String insertDaily = "INSERT INTO SITE_STATS (stat_name, stat_value, last_updated) VALUES ('daily_visits', 1, SYSDATE)";
                pstmt.close();
                pstmt = conn.prepareStatement(insertDaily);
                pstmt.executeUpdate();
            }

            conn.commit(); // 트랜잭션 커밋
            return true;
            
        } catch (SQLException e) {
            System.err.println("Visit recording failed. Rolling back transaction.");
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            return false;
        } finally {
            closeResources(rs, pstmt, conn);
        }
    }

    /**
     * 일일 방문자 수를 조회합니다.
     * @return 일일 방문자 수 (조회 실패 시 0)
     */
    public int getDailyCount() {
        return getCount("daily_visits");
    }

    /**
     * 누적 방문자 수를 조회합니다.
     * @return 누적 방문자 수 (조회 실패 시 0)
     */
    public int getTotalCount() {
        return getCount("total_visits");
    }
    
    private int getCount(String statName) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;
        
        String sql = "SELECT stat_value FROM SITE_STATS WHERE stat_name = ?";
        
        try {
            conn = DBManager.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, statName);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                count = rs.getInt("stat_value");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return count;
    }
}