<%@ page language="java" contentType="application/json; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.MemberDAO" %>
<%
    response.setContentType("application/json");
    String currentUser = (String) session.getAttribute("userId");
    String isAdmin = (String) session.getAttribute("isAdmin");
    if (currentUser == null || !"Y".equals(isAdmin)) {
        response.getWriter().write("{\"success\":false,\"error\":\"permission_denied\"}");
        return;
    }

    String userId = request.getParameter("userId");
    String newIsAdmin = request.getParameter("isAdmin");
    boolean success = false;
    if (userId != null && ("Y".equals(newIsAdmin) || "N".equals(newIsAdmin))) {
        MemberDAO dao = new MemberDAO();
        success = dao.updateUserRole(userId, newIsAdmin);
    }
    response.getWriter().write("{\"success\":" + success + "}");
%>
