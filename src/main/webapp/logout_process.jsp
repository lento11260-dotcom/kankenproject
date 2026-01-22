<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // セッションに保存されているユーザー情報をすべて削除（セッション無効化）
    session.invalidate(); 
    
    // ホーム画面にリダイレクト
    response.sendRedirect("kanken.jsp");
    
%>