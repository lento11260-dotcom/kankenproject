package model;

import java.sql.Timestamp;

public class MemberDTO {
    private String userid;
    private String userpw;
    private String username;
    private String email;
    private Timestamp regdate;
    private String isAdmin;
    private String isActive;
    private Timestamp lastLogin;
    private String profileImgPath;
    private String nickname;
    private String bio;
    // 기본 생성자
    public MemberDTO() {}

    // getter와 setter 메서드들
    public String getUserid() { return userid; }
    public void setUserid(String userid) { this.userid = userid; }
    
    public String getUserpw() { return userpw; }
    public void setUserpw(String userpw) { this.userpw = userpw; }
    
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public Timestamp getRegdate() { return regdate; }
    public void setRegdate(Timestamp regdate) { this.regdate = regdate; }
    
    public String getIsAdmin() { return isAdmin; }
    public void setIsAdmin(String isAdmin) { this.isAdmin = isAdmin; }
    
    public String getIsActive() { return isActive; }
    public void setIsActive(String isActive) { this.isActive = isActive; }

    public Timestamp getLastLogin() { return lastLogin; }
    public void setLastLogin(Timestamp lastLogin) { this.lastLogin = lastLogin; }

    public String getProfileImgPath() { return profileImgPath; }
    public void setProfileImgPath(String profileImgPath) { this.profileImgPath = profileImgPath; }
    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }
    public String getBio() { return bio; }
    public void setBio(String bio) { this.bio = bio; }
}