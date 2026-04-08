package controller;

import java.io.IOException;
import java.io.PrintWriter;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.Part;
import java.io.File;
import java.util.UUID;
import java.nio.file.Paths;

import model.MemberDAO;
import model.MemberDTO;

@WebServlet("/member/*")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
    maxFileSize = 1024 * 1024 * 10,       // 10MB
    maxRequestSize = 1024 * 1024 * 50     // 50MB
)
public class MemberController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private MemberDAO memberDAO = new MemberDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getPathInfo();
        if (action == null || action.equals("/")) {
            response.sendRedirect(request.getContextPath() + "/kanken");
            return;
        }

        switch (action) {
            case "/login":
                showLoginForm(request, response);
                break;
            case "/register":
                showRegisterForm(request, response);
                break;
            case "/mypage":
                showMyPage(request, response);
                break;
            case "/profile":
                showProfile(request, response);
                break;
            case "/logout":
                doLogout(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                break;
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getPathInfo();
        
        switch (action) {
            case "/login":
                doLogin(request, response);
                break;
            case "/register":
                doRegister(request, response);
                break;
            case "/updateProfile":
                doUpdateProfile(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                break;
        }
    }

    private void showLoginForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/member/login.jsp").forward(request, response);
    }

    private void showRegisterForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/member/register.jsp").forward(request, response);
    }

    private void showMyPage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/member/login");
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/member/mypage.jsp").forward(request, response);
    }

    private void showProfile(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/member/login");
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/member/profile.jsp").forward(request, response);
    }

    private void doLogin(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");
        PrintWriter script = response.getWriter();

        String userid = request.getParameter("user_id");
        String password = request.getParameter("password");

        if (userid == null || userid.trim().isEmpty() || 
            password == null || password.trim().isEmpty()) {
            script.println("<script>alert('ユーザーIDとパスワード를 모두 입력해주세요.'); history.back();</script>");
            return;
        }

        String storedHashedPassword = memberDAO.getHashedPassword(userid);
        MemberDTO earlyMemberInfo = memberDAO.getUserInfo(userid);

        if (earlyMemberInfo != null && "N".equalsIgnoreCase(earlyMemberInfo.getIsActive())) {
            script.println("<script>alert('このアカウントは無効化されています。'); history.back();</script>");
            return;
        }

        String mockHashedPasswordAttempt = "{bcrypt}MOCK_HASH_" + userid.length() + "_" + password.hashCode();
        
        if (storedHashedPassword != null && storedHashedPassword.equals(mockHashedPasswordAttempt)) {
            MemberDTO memberInfo = memberDAO.getUserInfo(userid);
            HttpSession session = request.getSession();
            session.setAttribute("userId", memberInfo.getUserid());
            String userName = (memberInfo.getUsername() != null && !memberInfo.getUsername().trim().isEmpty()) ? memberInfo.getUsername() : memberInfo.getUserid();
            session.setAttribute("userName", userName);
            session.setAttribute("isAdmin", memberInfo.getIsAdmin());

            try {
                memberDAO.updateLastLogin(userid);
            } catch (Exception e) {}

            script.println("<script>alert('" + userName + "様、ようこそ！'); location.href = '" + request.getContextPath() + "/post/list';</script>");
        } else {
            script.println("<script>alert('ユーザーIDまたはパスワードが正しくありません。'); history.back();</script>");
        }
    }

    private void doRegister(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html; charset=UTF-8");
        PrintWriter script = response.getWriter();

        String userid = request.getParameter("new_user_id");
        String email = request.getParameter("email");
        String password = request.getParameter("new_password");
        String confirmPassword = request.getParameter("confirm_password");

        if (userid == null || userid.trim().isEmpty() || password == null || confirmPassword == null) {
            script.println("<script>alert('全ての項目を入力してください。'); history.back();</script>");
            return;
        }

        if (!password.equals(confirmPassword)) {
            script.println("<script>alert('パスワードが一致しません。'); history.back();</script>");
            return;
        }

        if (memberDAO.checkIdDuplication(userid)) {
            script.println("<script>alert('このユーザーIDは既に使われています。'); history.back();</script>");
            return;
        }

        String hashedPassword = "{bcrypt}MOCK_HASH_" + userid.length() + "_" + password.hashCode();
        MemberDTO member = new MemberDTO();
        member.setUserid(userid);
        member.setUserpw(hashedPassword);
        member.setEmail(email);
        member.setUsername(userid);
        member.setIsAdmin("N");

        int result = memberDAO.insertMember(member);
        if (result > 0) {
            script.println("<script>alert('会員登録が完了しました。'); location.href = '" + request.getContextPath() + "/member/login';</script>");
        } else {
            script.println("<script>alert('会員登録に失敗しました。'); history.back();</script>");
        }
    }

    private void doLogout(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        session.invalidate();
        response.sendRedirect(request.getContextPath() + "/post/list");
    }

    private void doUpdateProfile(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        if (userId == null) {
            response.setContentType("text/html; charset=UTF-8");
            response.getWriter().println("<script>alert('DEBUG: userId is NULL! Session lost.'); history.back();</script>");
            return;
        }

        // 첨부파일 파싱을 먼저 트리거해야 getParameter가 정상 동작합니다 (Tomcat 특성)
        try {
            request.getParts();
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        String nickname = request.getParameter("nickname");
        String bio = request.getParameter("bio");
        
        System.out.println("[DEBUG] updateProfile - userId: " + userId + ", nickname: " + nickname + ", bio: " + bio);

        MemberDTO member = memberDAO.getMemberById(userId);
        if (member == null) {
            response.setContentType("text/html; charset=UTF-8");
            response.getWriter().println("<script>alert('DEBUG: member is NULL! getMemberById failed for: " + userId + "'); history.back();</script>");
            return;
        }

        member.setNickname(nickname);
        member.setBio(bio);

        Part filePart = request.getPart("profileImg");
        System.out.println("[DEBUG] filePart is: " + (filePart != null ? filePart.getName() + " size: " + filePart.getSize() : "null"));
        if (filePart != null && filePart.getSize() > 0) {
            String fileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            String ext = "";
            if (fileName.lastIndexOf(".") != -1) {
                ext = fileName.substring(fileName.lastIndexOf("."));
            }
            String newFileName = UUID.randomUUID().toString() + ext;
            
            // Tomcat 배포 디렉토리에 uploads/profiles 폴더 생성
            String uploadPath = request.getServletContext().getRealPath("") + File.separator + "uploads" + File.separator + "profiles";
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }
            
            filePart.write(uploadPath + File.separator + newFileName);
            
            // DB에 저장할 웹 경로
            member.setProfileImgPath(request.getContextPath() + "/uploads/profiles/" + newFileName);
        }

        boolean success = false;
        try {
            success = memberDAO.updateMember(member);
        } catch (Exception e) {
            response.setContentType("text/html; charset=UTF-8");
            response.getWriter().println("<script>alert('DEBUG: updateMember threw exception: " + e.getMessage() + "'); history.back();</script>");
            return;
        }
        
        if (success) {
            session.setAttribute("profileUpdateMsg", "プロフィールを更新しました。");
        } else {
            session.setAttribute("profileUpdateError", "プロフィールの更新に失敗しました。");
        }
        
        response.sendRedirect(request.getContextPath() + "/member/mypage");
    }
}
