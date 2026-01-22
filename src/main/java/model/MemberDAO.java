package model;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import model.DBManager;
import java.util.ArrayList;
import java.util.List;
import java.util.HashMap;
import java.util.Map;

public class MemberDAO {
    
    // 1. 회원 가입 (비밀번호는 이미 JSP에서 해싱되어 넘어옵니다.)
    public int insertMember(MemberDTO member) {
        // user_id, password, name, email, reg_date, is_admin
        String sql = "INSERT INTO users (user_id, password, name, email, reg_date, is_admin) " +
                      "VALUES (?, ?, ?, ?, SYSTIMESTAMP, ?)"; // reg_date는 DB에서 SYSTIMESTAMP로 처리
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return 0;
            }
            pstmt = conn.prepareStatement(sql);
            
            pstmt.setString(1, member.getUserid());
            pstmt.setString(2, member.getUserpw());
            // register.jsp 폼에는 name 필드가 없으므로, user_id를 name으로 대체합니다. (DB 스키마에 따라 조정 필요)
            pstmt.setString(3, member.getUsername() != null ? member.getUsername() : member.getUserid()); 
            pstmt.setString(4, member.getEmail());
            pstmt.setString(5, member.getIsAdmin() != null ? member.getIsAdmin() : "N"); // 기본값 'N'
            
            return pstmt.executeUpdate(); // 영향을 받은 행의 수 반환
            
        } catch (SQLException e) {
            System.err.println("Error inserting member: " + e.getMessage());
            e.printStackTrace();
            return 0; // 실패 시 0 반환
        } finally {
            closeResources(null, pstmt, conn);
        }
    }

    // 2. [추가됨] ID 중복 확인
    /**
     * 특정 사용자 ID가 DB에 이미 존재하는지 확인합니다.
     * @param userid 확인할 사용자 ID
     * @return 중복되면 true, 아니면 false
     */
    public boolean checkIdDuplication(String userid) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean isDuplicated = false;
        
        String sql = "SELECT COUNT(*) FROM users WHERE user_id = ?";
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return false;
            }
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, userid);
            rs = pstmt.executeQuery();
            
            if (rs.next() && rs.getInt(1) > 0) {
                isDuplicated = true; // 중복됨
            }
        } catch (SQLException e) {
            System.err.println("Error checking ID duplication: " + e.getMessage());
            e.printStackTrace();
            // DB 오류 시 중복 아님(false)으로 처리하여 일단 시도를 허용
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return isDuplicated;
    }


    // 3. [BCrypt용] 로그인 인증을 위해 DB에 저장된 해시 비밀번호만 조회 (기존 로직 유지)
    public String getHashedPassword(String userid) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        String hashedPassword = null;
        
        String sql = "SELECT password FROM users WHERE user_id = ?";
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return null;
            }
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, userid);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                hashedPassword = rs.getString("password");
            }
        } catch (SQLException e) {
            System.err.println("Error getting hashed password: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return hashedPassword;
    }
    
    // 4. [BCrypt용] 인증 성공 후 사용자 정보를 조회 (기존 로직 유지)
    public MemberDTO getUserInfo(String userid) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        MemberDTO member = null;
        
        // 비밀번호를 제외한 나머지 사용자 정보를 조회
        // include is_active if the column exists
        boolean hasIsActiveColumn = checkColumnExists("users", "is_active");
        boolean hasLastLoginColumn = checkColumnExists("users", "last_login");
         String sql;
        if (hasIsActiveColumn && hasLastLoginColumn) {
            sql = "SELECT user_id, name, email, reg_date, is_admin, is_active, last_login FROM users WHERE user_id = ?";
        } else if (hasIsActiveColumn) {
            sql = "SELECT user_id, name, email, reg_date, is_admin, is_active FROM users WHERE user_id = ?";
        } else if (hasLastLoginColumn) {
            sql = "SELECT user_id, name, email, reg_date, is_admin, last_login FROM users WHERE user_id = ?";
        } else {
            sql = "SELECT user_id, name, email, reg_date, is_admin FROM users WHERE user_id = ?";
        }
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return null;
            }
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, userid);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                member = new MemberDTO();
                member.setUserid(rs.getString("user_id"));
                member.setUsername(rs.getString("name"));
                member.setEmail(rs.getString("email"));
                member.setRegdate(rs.getTimestamp("reg_date"));
                member.setIsAdmin(rs.getString("is_admin"));
                if (hasIsActiveColumn) {
                    String activeVal = rs.getString("is_active");
                    if (activeVal != null) {
                        member.setIsActive(activeVal.trim().toUpperCase());
                    } else {
                        member.setIsActive("Y");
                    }
                } else {
                    member.setIsActive("Y");
                }
                if (hasLastLoginColumn) {
                    java.sql.Timestamp ts = rs.getTimestamp("last_login");
                    member.setLastLogin(ts);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting user info: " + e.getMessage());
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return member;
    }

    // 리소스 해제 유틸리티
    private void closeResources(ResultSet rs, Statement stmt, Connection conn) {
        try {
            if (rs != null) rs.close();
            if (stmt != null) stmt.close();
            if (conn != null) conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
    
    // 5. 모든 사용자 목록 조회 (관리자용)
    public List<MemberDTO> getAllMembers() {
        List<MemberDTO> memberList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        // 먼저 is_active 컬럼이 존재하는지 확인
        boolean hasIsActiveColumn = checkColumnExists("users", "is_active");
        boolean hasLastLoginColumn = checkColumnExists("users", "last_login");
        
        // 컬럼 존재 여부에 따라 SQL 쿼리 결정
        String sql;
        if (hasIsActiveColumn && hasLastLoginColumn) {
            sql = "SELECT user_id, name, email, reg_date, is_admin, is_active, last_login FROM users ORDER BY reg_date DESC";
        } else if (hasIsActiveColumn) {
            sql = "SELECT user_id, name, email, reg_date, is_admin, is_active FROM users ORDER BY reg_date DESC";
        } else if (hasLastLoginColumn) {
            sql = "SELECT user_id, name, email, reg_date, is_admin, last_login FROM users ORDER BY reg_date DESC";
        } else {
            sql = "SELECT user_id, name, email, reg_date, is_admin FROM users ORDER BY reg_date DESC";
        }
        
        System.out.println("[DEBUG] Executing SQL: " + sql);
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return memberList;
            }
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            System.out.println("[DEBUG] Successfully executed query");
            
            while (rs.next()) {
                MemberDTO member = new MemberDTO();
                member.setUserid(rs.getString("user_id"));
                member.setUsername(rs.getString("name"));
                member.setEmail(rs.getString("email"));
                member.setRegdate(rs.getTimestamp("reg_date"));
                member.setIsAdmin(rs.getString("is_admin"));
                // is_active 컬럼 값 설정 (존재할 경우에만)
                if (hasIsActiveColumn) {
                    member.setIsActive(rs.getString("is_active"));
                } else {
                    member.setIsActive("Y"); // 기본값 'Y' (활성 상태)
                }
                if (hasLastLoginColumn) {
                    member.setLastLogin(rs.getTimestamp("last_login"));
                }
                memberList.add(member);
            }
        } catch (SQLException e) {
            String errorMsg = "Error getting all members: " + e.getMessage();
            System.err.println(errorMsg);
            e.printStackTrace();
            // 예외를 던지지 않고 빈 리스트 반환 (컨트롤러에서 오류 처리)
            memberList = new ArrayList<>();
        } catch (Exception e) {
            String errorMsg = "Unexpected error in getAllMembers: " + e.getMessage();
            System.err.println(errorMsg);
            e.printStackTrace();
            memberList = new ArrayList<>();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return memberList;
    }
    
    /**
     * 특정 테이블에 컬럼이 존재하는지 확인합니다.
     * @param tableName 테이블 이름
     * @param columnName 컬럼 이름
     * @return 컬럼이 존재하면 true, 없으면 false
     */
    private boolean checkColumnExists(String tableName, String columnName) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        boolean exists = false;
        
        // Oracle에서 USER_TAB_COLUMNS를 사용하여 컬럼 존재 여부 확인
        String sql = "SELECT COUNT(*) FROM USER_TAB_COLUMNS WHERE TABLE_NAME = UPPER(?) AND COLUMN_NAME = UPPER(?)";
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return false;
            }
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, tableName);
            pstmt.setString(2, columnName);
            rs = pstmt.executeQuery();
            
            if (rs.next() && rs.getInt(1) > 0) {
                exists = true;
            }
        } catch (SQLException e) {
            System.err.println("Error checking column existence: " + e.getMessage());
            // 컬럼 확인 실패 시 false 반환 (안전한 기본값)
            exists = false;
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return exists;
    }
    
    // 6. 사용자 권한 변경 (관리자용)
    public boolean updateUserRole(String userId, String isAdmin) {
        String sql = "UPDATE users SET is_admin = ? WHERE user_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return false;
            }
            pstmt = conn.prepareStatement(sql);
            
            pstmt.setString(1, "Y".equals(isAdmin) ? "Y" : "N");
            pstmt.setString(2, userId);
            
            int result = pstmt.executeUpdate();
            return result > 0;
        } catch (SQLException e) {
            System.err.println("Error updating user role: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            closeResources(null, pstmt, conn);
        }
    }
    
    // 7. 사용자 계정 상태 변경 (활성/비활성화)
    public boolean updateUserStatus(String userId, boolean isActive) {
        // is_active 컬럼이 존재하는지 먼저 확인
        boolean hasIsActiveColumn = checkColumnExists("users", "is_active");
        if (!hasIsActiveColumn) {
            System.err.println("Warning: is_active column does not exist. Cannot update user status.");
            return false;
        }
        
        String sql = "UPDATE users SET is_active = ? WHERE user_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return false;
            }
            pstmt = conn.prepareStatement(sql);
            
            pstmt.setString(1, isActive ? "Y" : "N");
            pstmt.setString(2, userId);
            
            System.out.println("[DEBUG] Executing SQL: " + sql + " with is_active=" + (isActive ? "Y" : "N") + ", user_id=" + userId);
            int result = pstmt.executeUpdate();
            System.out.println("[DEBUG] updateUserStatus result: " + result);
            return result > 0;
        } catch (SQLException e) {
            System.err.println("Error updating user status: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            closeResources(null, pstmt, conn);
        }
    }
    
    // 8. 사용자 검색 (관리자용)
    public List<MemberDTO> searchUsers(String keyword) {
        List<MemberDTO> memberList = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        // 먼저 is_active 컬럼이 존재하는지 확인
        boolean hasIsActiveColumn = checkColumnExists("users", "is_active");
        
        // 컬럼 존재 여부에 따라 SQL 쿼리 결정
        String sql;
        if (hasIsActiveColumn) {
            sql = "SELECT user_id, name, email, reg_date, is_admin, is_active FROM users " +
                  "WHERE user_id LIKE ? OR name LIKE ? OR email LIKE ? ORDER BY reg_date DESC";
        } else {
            sql = "SELECT user_id, name, email, reg_date, is_admin FROM users " +
                  "WHERE user_id LIKE ? OR name LIKE ? OR email LIKE ? ORDER BY reg_date DESC";
        }
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return memberList;
            }
            pstmt = conn.prepareStatement(sql);
            
            String likeKeyword = "%" + keyword + "%";
            pstmt.setString(1, likeKeyword);
            pstmt.setString(2, likeKeyword);
            pstmt.setString(3, likeKeyword);
            
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                MemberDTO member = new MemberDTO();
                member.setUserid(rs.getString("user_id"));
                member.setUsername(rs.getString("name"));
                member.setEmail(rs.getString("email"));
                member.setRegdate(rs.getTimestamp("reg_date"));
                member.setIsAdmin(rs.getString("is_admin"));
                // is_active 컬럼 값 설정 (존재할 경우에만)
                if (hasIsActiveColumn) {
                    member.setIsActive(rs.getString("is_active"));
                } else {
                    member.setIsActive("Y"); // 기본값 'Y' (활성 상태)
                }
                memberList.add(member);
            }
        } catch (SQLException e) {
            System.err.println("Error searching users: " + e.getMessage());
            e.printStackTrace();
            // 예외 발생 시 빈 리스트 반환
            memberList = new ArrayList<>();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return memberList;
    }
    
    // 9. 사용자 수 통계 (관리자용)
    public Map<String, Integer> getUserStats() {
        Map<String, Integer> stats = new HashMap<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        // is_active 컬럼 존재 여부 확인
        boolean hasIsActiveColumn = checkColumnExists("users", "is_active");
        
        // 컬럼 존재 여부에 따라 SQL 쿼리 결정
        String sql;
        if (hasIsActiveColumn) {
            sql = "SELECT " +
                  "  COUNT(*) as total_users, " +
                  "  SUM(CASE WHEN is_admin = 'Y' THEN 1 ELSE 0 END) as admin_count, " +
                  "  SUM(CASE WHEN is_active = 'Y' THEN 1 ELSE 0 END) as active_users, " +
                  "  SUM(CASE WHEN is_active = 'N' THEN 1 ELSE 0 END) as inactive_users, " +
                  "  COUNT(DISTINCT TO_CHAR(reg_date, 'YYYY-MM-DD')) as days_count " +
                  "FROM users";
        } else {
            // is_active 컬럼이 없으면 전체 사용자를 활성 사용자로 간주
            sql = "SELECT " +
                  "  COUNT(*) as total_users, " +
                  "  SUM(CASE WHEN is_admin = 'Y' THEN 1 ELSE 0 END) as admin_count, " +
                  "  COUNT(*) as active_users, " +
                  "  0 as inactive_users, " +
                  "  COUNT(DISTINCT TO_CHAR(reg_date, 'YYYY-MM-DD')) as days_count " +
                  "FROM users";
        }
        
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return stats;
            }
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                stats.put("totalUsers", rs.getInt("total_users"));
                stats.put("adminCount", rs.getInt("admin_count"));
                stats.put("activeUsers", rs.getInt("active_users"));
                stats.put("inactiveUsers", rs.getInt("inactive_users"));
                stats.put("daysWithRegistrations", rs.getInt("days_count"));
            }
        } catch (SQLException e) {
            System.err.println("Error getting user stats: " + e.getMessage());
            e.printStackTrace();
            // 기본값 설정
            stats.put("totalUsers", 0);
            stats.put("adminCount", 0);
            stats.put("activeUsers", 0);
            stats.put("inactiveUsers", 0);
            stats.put("daysWithRegistrations", 0);
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return stats;
    }
    
    // 10. 마지막 로그인 시간 업데이트
    public boolean updateLastLogin(String userId) {
        boolean hasLastLogin = checkColumnExists("users", "last_login");
        if (!hasLastLogin) {
            return false; // no column to update
        }
        String sql = "UPDATE users SET last_login = SYSTIMESTAMP WHERE user_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) return false;
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, userId);
            int r = pstmt.executeUpdate();
            return r > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(null, pstmt, conn);
        }
    }

    // 11. ユーザーを恒久的に削除（管理者用）
    // 注意: 参照整合性により外部キーがある場合は削除が失敗することがあります。
    public boolean deleteUserPermanent(String userId) {
        String sql = "DELETE FROM users WHERE user_id = ?";
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBManager.getInstance().getConnection();
            if (conn == null) {
                System.err.println("Error: Could not get database connection");
                return false;
            }
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, userId);
            int result = pstmt.executeUpdate();
            System.out.println("[DEBUG] deleteUserPermanent result: " + result + " for userId=" + userId);
            return result > 0;
        } catch (SQLException e) {
            System.err.println("Error deleting user permanently: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            closeResources(null, pstmt, conn);
        }
    }

    // 마이페이지용: 회원 정보 조회
    public MemberDTO getMemberById(String userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        MemberDTO member = null;
        String sql = "SELECT user_id, name, email, reg_date, is_admin, is_active, last_login, profile_img_path, nickname, bio FROM users WHERE user_id = ?";
        try {
            conn = DBManager.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                member = new MemberDTO();
                member.setUserid(rs.getString("user_id"));
                member.setUsername(rs.getString("name"));
                member.setEmail(rs.getString("email"));
                member.setRegdate(rs.getTimestamp("reg_date"));
                member.setIsAdmin(rs.getString("is_admin"));
                member.setIsActive(rs.getString("is_active"));
                member.setLastLogin(rs.getTimestamp("last_login"));
                member.setProfileImgPath(rs.getString("profile_img_path"));
                member.setNickname(rs.getString("nickname"));
                member.setBio(rs.getString("bio"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            closeResources(rs, pstmt, conn);
        }
        return member;
    }

    // 마이페이지용: 회원 정보 수정
    public boolean updateMember(MemberDTO member) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        String sql = "UPDATE users SET nickname = ?, bio = ?, profile_img_path = ? WHERE user_id = ?";
        try {
            conn = DBManager.getInstance().getConnection();
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, member.getNickname());
            pstmt.setString(2, member.getBio());
            pstmt.setString(3, member.getProfileImgPath());
            pstmt.setString(4, member.getUserid());
            int result = pstmt.executeUpdate();
            return result > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            closeResources(null, pstmt, conn);
        }
    }
}