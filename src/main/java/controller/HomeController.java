package controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import model.PostDAO;
import model.PostDTO;
import model.VisitDAO;
import model.LikeDAO;

@WebServlet(urlPatterns = {"", "/", "/home", "/kanken", "/contact", "/privacy", "/terms", "/sitemap"})
public class HomeController extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private VisitDAO visitDAO;
    private PostDAO postDAO;
    private LikeDAO likeDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        visitDAO = new VisitDAO();
        postDAO = new PostDAO();
        likeDAO = new LikeDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String path = request.getRequestURI().substring(request.getContextPath().length());

        if (path.startsWith("/css/") || path.startsWith("/js/") || path.startsWith("/img/") || 
            path.startsWith("/fonts/") || path.startsWith("/uploads/")) {
            getServletContext().getNamedDispatcher("default").forward(request, response);
            return;
        }
        
        // Handle static pages
        if ("/contact".equals(path)) {
            request.getRequestDispatcher("/WEB-INF/views/main/contact.jsp").forward(request, response);
            return;
        } else if ("/privacy".equals(path)) {
            request.getRequestDispatcher("/WEB-INF/views/main/privacy.jsp").forward(request, response);
            return;
        } else if ("/terms".equals(path)) {
            request.getRequestDispatcher("/WEB-INF/views/main/terms.jsp").forward(request, response);
            return;
        } else if ("/sitemap".equals(path)) {
            request.getRequestDispatcher("/WEB-INF/views/main/sitemap.jsp").forward(request, response);
            return;
        }

        // Default: Home Page (/ or /kanken)
        // 1. Visit Stats
        try {
            visitDAO.recordVisit(); 
        } catch(Exception e) {
            e.printStackTrace();
        }
        int dailyVisits = visitDAO.getDailyCount();
        int totalVisits = visitDAO.getTotalCount();
        request.setAttribute("dailyVisits", dailyVisits);
        request.setAttribute("totalVisits", totalVisits);

        // 2. Posts & Categories
        String selectedCategory = request.getParameter("category");
        if (selectedCategory == null) {
            selectedCategory = "";
        }
        
        List<PostDTO> allPostsForCategory = postDAO.getAllPosts();
        
        // Category counts
        Map<String, Integer> categoryCounts = new HashMap<>();
        for (PostDTO p : allPostsForCategory) {
            String cat = p.getCategory();
            if (cat == null || cat.trim().isEmpty()) cat = "未分類";
            categoryCounts.put(cat, categoryCounts.getOrDefault(cat, 0) + 1);
        }
        request.setAttribute("categoryCounts", categoryCounts);

        // Recent posts (top 5 overall)
        int limit = Math.min(allPostsForCategory.size(), 5);
        List<PostDTO> recentPosts = allPostsForCategory.subList(0, limit);
        request.setAttribute("recentPosts", recentPosts);

        // Filter by category
        List<PostDTO> filteredPosts = selectedCategory.isEmpty() ? allPostsForCategory : postDAO.getPostsByCategory(selectedCategory);

        // Pagination
        int currentPage = 1;
        if (request.getParameter("page") != null) {
            try {
                currentPage = Integer.parseInt(request.getParameter("page"));
            } catch(NumberFormatException e) {
                currentPage = 1;
            }
        }
        int itemsPerPage = 5;
        int totalItems = filteredPosts.size();
        int totalPages = (int) Math.ceil((double) totalItems / itemsPerPage);
        
        int startIndex = (currentPage - 1) * itemsPerPage;
        int endIndex = Math.min(startIndex + itemsPerPage, totalItems);
        
        List<PostDTO> displayPosts = new ArrayList<>();
        if (startIndex < totalItems) {
            displayPosts = filteredPosts.subList(startIndex, endIndex);
        }
        
        Map<Integer, Integer> likeCounts = new HashMap<>();
        for (PostDTO p : displayPosts) {
            likeCounts.put(p.getPostId(), likeDAO.getPostLikeCount(p.getPostId()));
        }
        
        request.setAttribute("selectedCategory", selectedCategory);
        request.setAttribute("displayPosts", displayPosts);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("likeCounts", likeCounts);

        request.getRequestDispatcher("/WEB-INF/views/main/kanken.jsp").forward(request, response);
    }
}
