package controller;

import java.io.IOException;
import java.util.List;
import java.util.HashMap;
import java.util.Map;
import java.util.Stack;
import java.util.ArrayList;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.PostDAO;
import model.PostDTO;
import model.CommentDAO;
import model.CommentDTO;
import model.LikeDAO;

@WebServlet("/post/*")
public class PostController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private PostDAO postDAO;
    private CommentDAO commentDAO;
    private LikeDAO likeDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        postDAO = new PostDAO();
        commentDAO = new CommentDAO();
        likeDAO = new LikeDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getPathInfo();
        if (action == null || action.equals("/") || action.equals("/list")) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        switch (action) {
            case "/view":
                viewPost(request, response);
                break;
            case "/write":
                showWriteForm(request, response);
                break;
            case "/edit":
                showEditForm(request, response);
                break;
            case "/search":
                searchPosts(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getPathInfo();
        
        switch (action) {
            case "/write":
                doWrite(request, response);
                break;
            case "/edit":
                doEdit(request, response);
                break;
            case "/delete":
                processDelete(request, response);
                break;
            case "/like":
                doLike(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                break;
        }
    }

    private void viewPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam == null || !idParam.matches("\\d+")) {
            response.sendRedirect(request.getContextPath() + "/kanken?error=invalid_id");
            return;
        }

        int id = Integer.parseInt(idParam);
        PostDTO currentPost = postDAO.getPostById(id);
        
        if (currentPost == null) {
            response.sendRedirect(request.getContextPath() + "/kanken?error=notfound");
            return;
        }

        postDAO.incrementViewCount(id);
        currentPost.setViewCount(currentPost.getViewCount() + 1);

        List<CommentDTO> comments = commentDAO.getCommentsByPostId(id);
        
        HttpSession session = request.getSession();
        String currentUserId = (String) session.getAttribute("userId");
        
        int likeCount = likeDAO.getPostLikeCount(id);
        boolean hasLiked = false;
        if (currentUserId != null) {
            hasLiked = likeDAO.hasPostLike(id, currentUserId);
        }

        // Tree structure for comments
        Map<Integer, List<CommentDTO>> replyMap = new HashMap<>();
        for (CommentDTO c : comments) {
            int parent = c.getParentId();
            if (!replyMap.containsKey(parent)) replyMap.put(parent, new ArrayList<>());
            replyMap.get(parent).add(c);
        }
        
        request.setAttribute("currentPost", currentPost);
        request.setAttribute("comments", comments);
        request.setAttribute("replyMap", replyMap);
        request.setAttribute("likeCount", likeCount);
        request.setAttribute("hasLiked", hasLiked);
        
        request.getRequestDispatcher("/WEB-INF/views/post/post.jsp").forward(request, response);
    }

    private void showWriteForm(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        if (session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/member/login");
            return;
        }
        request.getRequestDispatcher("/WEB-INF/views/post/write.jsp").forward(request, response);
    }

    private void doWrite(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        
        if (userId == null) {
            response.sendRedirect(request.getContextPath() + "/member/login");
            return;
        }
        
        String title = request.getParameter("title");
        String content = request.getParameter("content");
        String category = request.getParameter("category");
        String tags = request.getParameter("tags");

        if (title == null || content == null || title.trim().isEmpty() || content.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/post/write?error=empty");
            return;
        }

        PostDTO post = new PostDTO();
        post.setTitle(title);
        post.setContent(content);
        post.setCategory(category);
        post.setTags(tags);
        post.setUserId(userId);
        
        // Use userName from session
        String userName = (String) session.getAttribute("userName");
        if (userName != null) {
            post.setUserName(userName);
        }

        int result = postDAO.insertPost(post);
        if (result > 0) {
            response.sendRedirect(request.getContextPath() + "/?success=posted");
        } else {
            response.sendRedirect(request.getContextPath() + "/post/write?error=fail");
        }
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam == null || !idParam.matches("\\d+")) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        int id = Integer.parseInt(idParam);
        PostDTO post = postDAO.getPostById(id);
        
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        String isAdmin = (String) session.getAttribute("isAdmin");

        if (post == null || userId == null || (!userId.equals(post.getUserId()) && !"Y".equals(isAdmin))) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        request.setAttribute("post", post);
        request.getRequestDispatcher("/WEB-INF/views/post/editPost.jsp").forward(request, response);
    }

    private void doEdit(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String idParam = request.getParameter("id");
        if (idParam == null || !idParam.matches("\\d+")) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        int id = Integer.parseInt(idParam);
        PostDTO post = postDAO.getPostById(id);
        
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        String isAdmin = (String) session.getAttribute("isAdmin");

        if (post == null || userId == null || (!userId.equals(post.getUserId()) && !"Y".equals(isAdmin))) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        String title = request.getParameter("title");
        String content = request.getParameter("content");
        String category = request.getParameter("category");
        String tags = request.getParameter("tags");

        if (title == null || content == null || title.trim().isEmpty() || content.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/post/edit?id=" + id + "&error=empty");
            return;
        }

        int result = postDAO.updatePost(id, post.getUserId(), title, category, content, tags);
        if (result > 0) {
            response.sendRedirect(request.getContextPath() + "/post/view?id=" + id + "&success=edited");
        } else {
            response.sendRedirect(request.getContextPath() + "/post/edit?id=" + id + "&error=fail");
        }
    }

    private void processDelete(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Handle AJAX request for deleting post
        String postIdParam = request.getParameter("postId");
        if (postIdParam == null || !postIdParam.matches("\\d+")) {
            response.getWriter().write("FAIL: Invalid post ID");
            return;
        }

        int id = Integer.parseInt(postIdParam);
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        String isAdmin = (String) session.getAttribute("isAdmin");
        
        if (userId == null) {
            response.getWriter().write("FAIL: Login required");
            return;
        }

        boolean isAdminUser = "Y".equals(isAdmin);
        int result = 0;
        if (isAdminUser) {
            result = postDAO.deletePostAdmin(id) ? 1 : 0;
        } else {
            result = postDAO.deletePost(id, userId);
        }
        if (result > 0) {
            response.getWriter().write("SUCCESS");
        } else {
            response.getWriter().write("FAIL: Delete failed or unauthorized");
        }
    }

    private void doLike(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Handle AJAX request for like toggle
        String postIdParam = request.getParameter("postId");
        HttpSession session = request.getSession();
        String userId = (String) session.getAttribute("userId");
        
        if (userId == null) {
            response.getWriter().write("FAIL: Login required");
            return;
        }
        
        if (postIdParam == null || !postIdParam.matches("\\d+")) {
            response.getWriter().write("FAIL: Invalid post ID");
            return;
        }
        
        int postId = Integer.parseInt(postIdParam);
        boolean hasLiked = likeDAO.hasPostLike(postId, userId);
        boolean success = false;
        
        try {
            if (hasLiked) {
                success = likeDAO.removePostLike(postId, userId) > 0;
            } else {
                success = likeDAO.addPostLike(postId, userId) > 0;
            }
            
            if (success) {
                int newCount = likeDAO.getPostLikeCount(postId);
                response.getWriter().write("SUCCESS:" + !hasLiked + ":" + newCount);
            } else {
                response.getWriter().write("FAIL: DB Error");
            }
        } catch (Exception e) {
            response.getWriter().write("FAIL: Exception occurred");
        }
    }
    
    private void searchPosts(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String query = request.getParameter("query");
        if (query == null) query = "";
        
        List<PostDTO> results = postDAO.searchPosts(query);
        request.setAttribute("query", query);
        request.setAttribute("results", results);
        request.getRequestDispatcher("/WEB-INF/views/post/search.jsp").forward(request, response);
    }
}
