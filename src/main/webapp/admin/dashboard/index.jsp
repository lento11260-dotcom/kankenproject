<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.MemberDAO" %>
<%@ page import="model.MemberDTO" %>
<%@ page import="java.util.*" %>
<%
    // セッションチェック
    String userId = (String) session.getAttribute("userId");
    String isAdmin = (String) session.getAttribute("isAdmin");
    String contextPath = request.getContextPath();
    if (userId == null || !"Y".equals(isAdmin)) {
        request.getRequestDispatcher("/WEB-INF/views/error/no_privileges.jsp").forward(request, response);
        return;
    }

    // DAOからデータ取得
    MemberDAO memberDAO = new MemberDAO();
    Map<String, Integer> userStats = memberDAO.getUserStats();
    List<MemberDTO> recentMembers = memberDAO.searchUsers("");
    if (recentMembers.size() > 5) {
        recentMembers = recentMembers.subList(0, 5);
    }

    request.setAttribute("userStats", userStats);
    request.setAttribute("recentMembers", recentMembers);

    // 管理ダッシュボードのビューにフォワード
    request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
%>