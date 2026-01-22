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
    String userid = request.getParameter("new_user_id");
    String email = request.getParameter("email");
    String password = request.getParameter("new_password");
    String confirmPassword = request.getParameter("confirm_password");
    // register.jsp에는 name 필드가 없으므로, ID를 이름으로 사용
    String name = userid; 

    // 2. 서버 측 유효성 검사
    if (userid == null || userid.trim().isEmpty() || 
        email == null || email.trim().isEmpty() || 
        password == null || password.trim().isEmpty() ||
        confirmPassword == null || confirmPassword.trim().isEmpty()) {
        
        script.println("<script>");
        script.println("alert('全ての項目を入力してください。');");
        script.println("history.back();");
        script.println("</script>");
        return;
    }

    // 비밀번호 일치 확인
    if (!password.equals(confirmPassword)) {
        script.println("<script>");
        script.println("alert('パスワードが一致しません。確認してください。');");
        script.println("history.back();");
        script.println("</script>");
        return;
    }

    MemberDAO dao = new MemberDAO();

    // 3. ID 중복 확인
    if (dao.checkIdDuplication(userid)) {
        script.println("<script>");
        script.println("alert('このユーザーIDは既に使われています。別のIDを入力してください。');");
        script.println("history.back();");
        script.println("</script>");
        return;
    }
    
    // 4. 비밀번호 해싱 (보안: 실제 구현 시 반드시 BCrypt 등의 라이브러리를 사용해야 합니다.)
    // ⚠️ 경고: 실제 환경에서는 이처럼 임의의 문자열을 사용하지 말고, BCrypt 라이브러리를 통해 안전하게 비밀번호를 해싱해야 합니다.
    String hashedPassword = "{bcrypt}MOCK_HASH_" + userid.length() + "_" + password.hashCode(); 
    
    // 5. DTO 객체 생성 및 데이터 설정
    MemberDTO member = new MemberDTO();
    member.setUserid(userid);
    member.setUserpw(hashedPassword); 
    member.setEmail(email);
    member.setUsername(name); 
    member.setIsAdmin("N"); // 일반 사용자 기본값

    // 6. DB에 회원 정보 삽입
    int result = dao.insertMember(member);

    if (result > 0) {
        // 성공 시: 로그인 페이지로 이동
        script.println("<script>");
        script.println("alert('会員登録が完了しました。ログインしてください。');");
        script.println("location.href = 'login.jsp';"); 
        script.println("</script>");
    } else {
        // 실패 시: 에러 메시지 출력 후 복귀
        script.println("<script>");
        script.println("alert('会員登録に失敗しました。データベースの状態を確認してください。');");
        script.println("history.back();");
        script.println("</script>");
    }
%>