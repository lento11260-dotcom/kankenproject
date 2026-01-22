package controller;

import java.io.IOException;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.MemberDAO;
import model.MemberDTO;
import model.PostDAO;

@WebServlet("/admin/*")
public class AdminController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private MemberDAO memberDAO = new MemberDAO();
    private PostDAO postDAO = new PostDAO();
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        String isAdmin = (String) session.getAttribute("isAdmin");
        
        // 관리자 권한 확인
        if (userId == null || !"Y".equals(isAdmin)) {
            // Forward to a friendly page informing the user they lack privileges
            request.getRequestDispatcher("/WEB-INF/views/error/no_privileges.jsp").forward(request, response);
            return;
        }
        
        String action = request.getPathInfo();
        if (action == null || action.equals("/")) {
            action = "/dashboard";
        }
        
        try {
            switch (action) {
                case "/dashboard":
                    showDashboard(request, response);
                    break;
                case "/users":
                    listUsers(request, response);
                    break;
                case "/users/count":
                    usersCount(request, response);
                    break;
                case "/posts":
                    listPosts(request, response);
                    break;
                case "/settings":
                    showSettings(request, response);
                    break;
                case "/stats":
                    showStats(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException(e);
        }
    }
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        String isAdmin = (String) session.getAttribute("isAdmin");
        
        // 관리자 권한 확인
        if (userId == null || !"Y".equals(isAdmin)) {
            request.getRequestDispatcher("/WEB-INF/views/error/no_privileges.jsp").forward(request, response);
            return;
        }
        
        String action = request.getPathInfo();
        if (action == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }
        
        try {
            switch (action) {
                case "/update-role":
                    updateUserRole(request, response);
                    break;
                case "/update-status":
                    updateUserStatus(request, response);
                    break;
                case "/delete-user":
                    deleteUser(request, response);
                    break;
                case "/delete-post":
                    deletePost(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_NOT_FOUND);
                    break;
            }
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException(e);
        }
    }
    
    private void showSettings(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Simple placeholder settings page
        request.getRequestDispatcher("/WEB-INF/views/admin/settings.jsp").forward(request, response);
    }
    
    private void showDashboard(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // 대시보드 통계 정보 조회
        Map<String, Integer> userStats = memberDAO.getUserStats();
        request.setAttribute("userStats", userStats);
        
        // 최근 가입자 목록 (5명)
        List<MemberDTO> recentMembers = memberDAO.searchUsers("");
        if (recentMembers.size() > 5) {
            recentMembers = recentMembers.subList(0, 5);
        }
        request.setAttribute("recentMembers", recentMembers);
        
        // 최근 게시물 목록 (5개)
        List<model.PostDTO> recentPosts = postDAO.getAllPosts();
        if (recentPosts != null && recentPosts.size() > 5) {
            recentPosts = recentPosts.subList(0, 5);
        }
        request.setAttribute("recentPosts", recentPosts);
        
        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }
    
    private void listUsers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        List<MemberDTO> userList;
        int userCount = 0;
        try {
            if (keyword != null && !keyword.trim().isEmpty()) {
                userList = memberDAO.searchUsers(keyword);
                request.setAttribute("searchKeyword", keyword);
            } else {
                userList = memberDAO.getAllMembers();
            }
            userCount = userList != null ? userList.size() : 0;
        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("Error in listUsers: " + e.getMessage());
            e.printStackTrace();
            userList = new java.util.ArrayList<MemberDTO>();
            userCount = 0;
            request.setAttribute("userListError", true);
            request.setAttribute("errorMessage", "ユーザー一覧の取得中にエラーが発生しました: " + e.getMessage());
        }
        request.setAttribute("userList", userList);
        request.setAttribute("userCount", userCount);
        request.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(request, response);
    }
    
    private void usersCount(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int count = 0;
        try {
            java.util.List<model.MemberDTO> list = memberDAO.getAllMembers();
            count = list != null ? list.size() : 0;
        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.setContentType("application/json;charset=UTF-8");
            response.getWriter().write("{\"error\": \"DB_ERROR\"}");
            return;
        }
        response.setContentType("application/json;charset=UTF-8");
        response.getWriter().write("{\"count\": " + count + "}");
    }
    
    private void listPosts(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // 게시물 목록 조회 로직 (PostDAO에 해당 메서드가 구현되어 있다고 가정)
        List<model.PostDTO> postList = postDAO.getAllPosts();
        request.setAttribute("postList", postList);
        
        request.getRequestDispatcher("/WEB-INF/views/admin/posts.jsp").forward(request, response);
    }
    
    private void showStats(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // 통계 정보 조회 로직
        // Map<String, Object> stats = new HashMap<>();
        // stats.put("userStats", memberDAO.getUserStats());
        // stats.put("postStats", postDAO.getPostStats());
        // request.setAttribute("stats", stats);
        
        request.getRequestDispatcher("/WEB-INF/views/admin/stats.jsp").forward(request, response);
    }
    
    private void updateUserRole(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String userId = request.getParameter("userId");
        String isAdmin = request.getParameter("isAdmin");
        
        boolean success = memberDAO.updateUserRole(userId, isAdmin);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write("{\"success\":" + success + "}");
    }
    
    private void updateUserStatus(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String userId = request.getParameter("userId");
        boolean isActive = "true".equals(request.getParameter("isActive"));
        
        System.out.println("[DEBUG] admin/update-status called for userId=" + userId + ", isActive=" + isActive);
        
        boolean success = memberDAO.updateUserStatus(userId, isActive);
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write("{\"success\":" + success + "}");
    }
    
    private void deleteUser(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String userId = request.getParameter("userId");
        String currentUser = (String) request.getSession().getAttribute("userId");
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        // 자기 자신은 삭제 불가
        if (userId == null || userId.equals(currentUser)) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.getWriter().write("{\"success\":false, \"error\": \"cannot_delete_self\"}");
            return;
        }
        
        boolean success = false;
        try {
            success = memberDAO.deleteUserPermanent(userId);
        } catch (Exception e) {
            e.printStackTrace();
            success = false;
        }
        
        response.getWriter().write("{\"success\":" + success + "}");
    }
    
    private void deletePost(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String postId = request.getParameter("postId");
        String currentUser = (String) request.getSession().getAttribute("userId");
        boolean success = false;
        try {
            int pid = Integer.parseInt(postId);
            success = postDAO.deletePostAdmin(pid);
        } catch (NumberFormatException e) {
            success = false;
        }
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write("{\"success\":" + success + "}");
    }
}