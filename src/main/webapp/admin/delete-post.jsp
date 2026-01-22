<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.PostDAO" %>
<%
    response.setContentType("application/json");
    String currentUser = (String) session.getAttribute("userId");
    String isAdmin = (String) session.getAttribute("isAdmin");
    if (currentUser == null || !"Y".equals(isAdmin)) {
        response.getWriter().write("{\"success\":false,\"error\":\"permission_denied\"}");
        return;
    }

    String postId = request.getParameter("postId");
    boolean success = false;
    try {
        int pid = Integer.parseInt(postId);
        PostDAO dao = new PostDAO();
        success = dao.deletePostAdmin(pid);
    } catch (Exception e) {
        success = false;
    }
    response.getWriter().write("{\"success\":" + success + "}");
%>
