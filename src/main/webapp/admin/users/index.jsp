<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.MemberDAO" %>
<%@ page import="model.MemberDTO" %>
<%@ page import="java.util.*" %>
<%
    String userId = (String) session.getAttribute("userId");
    String isAdmin = (String) session.getAttribute("isAdmin");
    String contextPath = request.getContextPath();
    if (userId == null || !"Y".equals(isAdmin)) {
        request.getRequestDispatcher("/WEB-INF/views/error/no_privileges.jsp").forward(request, response);
        return;
    }

    MemberDAO memberDAO = new MemberDAO();
    String keyword = request.getParameter("keyword");
    List<MemberDTO> userList;
    if (keyword != null && !keyword.trim().isEmpty()) {
        userList = memberDAO.searchUsers(keyword);
    } else {
        userList = memberDAO.getAllMembers();
    }
    request.setAttribute("userList", userList);
    request.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(request, response);
%>