<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.MemberDTO" %>
<%@ page import="model.MemberDAO" %>
<%@ page import="java.io.PrintWriter" %>
<%
    // 응답 및 요청 인코딩 설정
    request.setCharacterEncoding("UTF-8");
    response.setContentType("text/html; charset=UTF-8");
    PrintWriter script = response.getWriter();

    // 1. 폼 데이터 수신
    String userid = request.getParameter("user_id");
    String password = request.getParameter("password"); // 사용자가 입력한 평문 비밀번호
    
    // 2. 서버 측 유효성 검사
    if (userid == null || userid.trim().isEmpty() || 
        password == null || password.trim().isEmpty()) {
        
        script.println("<script>");
        script.println("alert('ユーザーIDとパスワードを全て入力してください。');");
        script.println("history.back();");
        script.println("</script>");
        return;
    }

    MemberDAO dao = new MemberDAO();
    String storedHashedPassword = dao.getHashedPassword(userid);
    // Also fetch user info early to check active status before password verification
    MemberDTO earlyMemberInfo = dao.getUserInfo(userid);
    if (earlyMemberInfo != null) {
        String earlyActive = earlyMemberInfo.getIsActive();
        System.out.println("[DEBUG] pre-auth check user=" + userid + ", is_active=" + earlyActive);
        if (earlyActive != null && earlyActive.equalsIgnoreCase("N")) {
            script.println("<script>");
            script.println("alert('このアカウントは無効化されています。ログインできません。');");
            script.println("history.back();");
            script.println("</script>");
            return;
        }
    }
    
    // 3. 인증 처리
    boolean loginSuccess = false;
    
    if (storedHashedPassword != null) {
        // 🚨🚨🚨 보안 경고: 실제 환경에서는 이 로직을 사용하지 마세요! 🚨🚨🚨
        // 실제로는 BCrypt.checkpw(password, storedHashedPassword)를 사용해야 합니다.
        // 현재는 register_process.jsp에서 사용했던 모의(Mock) 해싱 로직과 일치하는지 확인합니다.
        
        // register_process.jsp의 모의 해시 생성 로직: 
        // "{bcrypt}MOCK_HASH_" + userid.length() + "_" + password.hashCode()
        
        // 사용자가 입력한 평문 비밀번호를 사용하여 모의 해시를 다시 생성
        String mockHashedPasswordAttempt = "{bcrypt}MOCK_HASH_" + userid.length() + "_" + password.hashCode();
        
        // 저장된 해시와 입력된 해시 시도가 일치하는지 확인
        if (storedHashedPassword.equals(mockHashedPasswordAttempt)) {
            loginSuccess = true;
        } else {
             // 모의 해시가 일치하지 않는 경우 (비밀번호 불일치)
             System.out.println("Mock Hash Mismatch: Stored=" + storedHashedPassword + ", Attempt=" + mockHashedPasswordAttempt);
        }
        
    }
    // 🚨🚨🚨 실제 BCrypt 비교 로직 예시 (주석 처리) 🚨🚨🚨
    /*
    if (storedHashedPassword != null && BCrypt.checkpw(password, storedHashedPassword)) {
        loginSuccess = true;
    }
    */
    
    // 4. 로그인 성공/실패 처리
    if (loginSuccess) {
        // 인증에 성공하면 사용자 정보를 DB에서 가져옵니다. (비밀번호 제외)
        MemberDTO memberInfo = dao.getUserInfo(userid);
        
        if (memberInfo != null) {
            // Account active check: if account is deactivated (is_active = 'N'), reject login
            String acctActive = memberInfo.getIsActive();
            System.out.println("[DEBUG] login attempt for user=" + userid + ", is_active(from DB)=" + acctActive + ", storedHash=" + storedHashedPassword);
            if (acctActive != null && acctActive.equalsIgnoreCase("N")) {
                script.println("<script>");
                script.println("alert('このアカウントは無効化されています。ログインできません。');");
                script.println("history.back();");
                script.println("</script>");
                return;
            }

            // 세션 생성 및 정보 저장
            session.setAttribute("userId", memberInfo.getUserid());
            // 이름이 있으면 이름, 없으면 ID를 이름으로 사용
            String userName = memberInfo.getUsername() != null && !memberInfo.getUsername().trim().isEmpty() ? memberInfo.getUsername() : memberInfo.getUserid();
            session.setAttribute("userName", userName); 
            // DB에 저장된 관리자 여부(is_admin)를 세션에 저장 ("Y"이면 관리자)
            session.setAttribute("isAdmin", memberInfo.getIsAdmin());
            
            // 성공 메시지 출력 후 메인 페이지로 이동
            // Update last login timestamp (best-effort)
            try {
                dao.updateLastLogin(userid);
            } catch (Exception e) {
                System.out.println("Warning: Failed to update last login for user " + userid + ": " + e.getMessage());
            }
            script.println("<script>");
            script.println("alert('" + userName + "様、ようこそ！');");
            script.println("location.href = 'kanken.jsp';"); // 메인 페이지로 이동
            script.println("</script>");
        } else {
            // DB에서 사용자 정보를 가져오지 못한 경우 (심각한 오류)
            script.println("<script>");
            script.println("alert('ユーザー情報の取得中に致命的なエラーが発生しました。');");
            script.println("history.back();");
            script.println("</script>");
        }
    } else {
        // 로그인 실패 (ID 없음 또는 비밀번호 불일치)
        script.println("<script>");
        script.println("alert('ユーザーIDまたはパスワードが正しくありません。');");
        script.println("history.back();");
        script.println("</script>");
    }
%>