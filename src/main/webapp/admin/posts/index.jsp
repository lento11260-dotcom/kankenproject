<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.PostDAO" %>
<%@ page import="model.PostDTO" %>
<%@ page import="java.util.*" %>
<%
    String userId = (String) session.getAttribute("userId");
    String isAdmin = (String) session.getAttribute("isAdmin");
    String contextPath = request.getContextPath();
    if (userId == null || !"Y".equals(isAdmin)) {
        request.getRequestDispatcher("/WEB-INF/views/error/no_privileges.jsp").forward(request, response);
        return;
    }

    PostDAO postDAO = new PostDAO();
    List<PostDTO> postList = postDAO.getAllPosts();
    request.setAttribute("postList", postList);
    request.getRequestDispatcher("/WEB-INF/views/admin/posts.jsp").forward(request, response);
%>