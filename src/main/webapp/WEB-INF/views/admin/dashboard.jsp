<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    // Controller가 설정한 request attribute들을 간단히 출력하는 placeholder 뷰입니다.
    Map<String, Integer> userStats = (Map<String, Integer>) request.getAttribute("userStats");
    List recentMembers = (List) request.getAttribute("recentMembers");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理者ダッシュボード</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
    <style>
        /* Dashboard local styles - lightweight and self-contained */
        :root{
            --bg:#f6f8fb; --card:#ffffff; --muted:#6b7280; --accent:#2563eb;
            --radius:10px; --shadow: 0 6px 18px rgba(16,24,40,0.08);
        }
        body { background: var(--bg); font-family: "Segoe UI", Roboto, "Noto Sans", Arial, sans-serif; color:#111827; margin:0; padding:0 18px 60px; }
        .container{ max-width:1100px; margin:28px auto; }
        header.dashboard-header{ display:flex; align-items:center; justify-content:space-between; gap:12px; margin-bottom:18px; }
        header.dashboard-header h1{ font-size:1.6rem; margin:0; }
        .subtle{ color:var(--muted); font-size:0.95rem; }

        .stats-grid{ display:grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap:16px; margin-bottom:22px; }
        .stat-card{ background:var(--card); border-radius:var(--radius); box-shadow:var(--shadow); padding:16px; display:flex; flex-direction:column; }
        .stat-value{ font-size:1.6rem; font-weight:700; color:#0f172a; }
        .stat-label{ color:var(--muted); margin-top:6px; font-size:0.95rem; }
        .stat-meta{ margin-top:10px; display:flex; gap:8px; align-items:center; }
        .stat-badge{ background:rgba(37,99,235,0.08); color:var(--accent); padding:4px 8px; border-radius:999px; font-size:0.8rem; }

        .panel{ background:var(--card); border-radius:var(--radius); box-shadow:var(--shadow); padding:14px; }
        .panel h3{ margin:0 0 12px 0; font-size:1.05rem; }

        table.recent{ width:100%; border-collapse:collapse; }
        table.recent th, table.recent td{ text-align:left; padding:10px 12px; border-bottom:1px solid #eef2f6; }
        table.recent th{ font-size:0.9rem; color:var(--muted); font-weight:600; }
        table.recent td .member-id{ font-weight:600; }
        .actions{ display:flex; gap:8px; }
        .btn{ background:transparent; border:1px solid #e6eefc; color:var(--accent); padding:6px 10px; border-radius:8px; cursor:pointer; font-size:0.9rem; }
        .btn.ghost{ background:transparent; border-color:transparent; color:var(--muted); }

        @media (max-width:520px){ body{ padding:10px; } .stat-value{ font-size:1.2rem; } table.recent th:nth-child(3), table.recent td:nth-child(3){ display:none; } }
    </style>
</head>
<body>
    <%@ include file="/WEB-INF/includes/site_header.jsp" %>

    <div class="container">
        <header class="dashboard-header">
            <div>
                <h1>管理者ダッシュボード</h1>
                <div class="subtle">システム概要と最近のアクティビティ</div>
            </div>
            <div class="actions">
                <a class="btn" href="<%= request.getContextPath() %>/admin/users">ユーザー一覧</a>
                <a class="btn" href="<%= request.getContextPath() %>/admin/posts">投稿一覧</a>
                <a class="btn" href="<%= request.getContextPath() %>/admin/settings">設定</a>
            </div>
        </header>

        <!-- Stats cards -->
        <section class="stats-grid">
            <% if (userStats != null && !userStats.isEmpty()) {
                   for (String key : userStats.keySet()) {
                       Integer val = userStats.get(key);
            %>
            <div class="stat-card">
                <div class="stat-value"><%= val %></div>
                <div class="stat-label"><%= key %></div>
                <div class="stat-meta">
                    <span class="stat-badge">Live</span>
                    <span class="subtle">今月の集計</span>
                </div>
            </div>
            <%   }
               } else { %>
            <div class="stat-card">
                <div class="stat-value">–</div>
                <div class="stat-label">統計データなし</div>
            </div>
            <% } %>
        </section>

        <!-- 最近の登録ユーザー -->
        <section class="panel">
            <h3>最近の登録ユーザー</h3>
            <% if (recentMembers != null && !recentMembers.isEmpty()) { %>
            <table class="recent" role="table">
                <thead>
                    <tr>
                        <th>ユーザーID</th>
                        <th>名前</th>
                        <th>登録日</th>
                        <th style="width:110px">操作</th>
                    </tr>
                </thead>
                <tbody>
                <% for (Object m : recentMembers) {
                       model.MemberDTO md = (model.MemberDTO) m; %>
                    <tr>
                        <td><span class="member-id"><%= md.getUserid() %></span></td>
                        <td><%= md.getUsername() %></td>
                        <td class="subtle"><%= md.getRegdate() %></td>
                        <td>
                            <div class="actions">
                                <a class="btn ghost" href="<%= request.getContextPath() %>/admin/users/view?userid=<%= md.getUserid() %>">表示</a>
                                <a class="btn" href="<%= request.getContextPath() %>/admin/users/edit?userid=<%= md.getUserid() %>">編集</a>
                            </div>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
            <% } else { %>
                <div class="subtle">最近登録されたユーザーはいません。</div>
            <% } %>
        </section>

        <!-- 最近の投稿 -->
        <section class="panel" style="margin-top:16px;">
            <h3>最近の投稿</h3>
            <% List recentPosts = (List) request.getAttribute("recentPosts"); %>
            <% if (recentPosts != null && !recentPosts.isEmpty()) { %>
            <table class="recent" role="table">
                <thead>
                    <tr><th>ID</th><th>タイトル</th><th>作成者</th><th>日付</th><th>操作</th></tr>
                </thead>
                <tbody>
                <% for (Object p : recentPosts) { model.PostDTO pd = (model.PostDTO) p; %>
                    <tr>
                        <td><%= pd.getPostId() %></td>
                        <td><a href="<%= request.getContextPath() %>/post.jsp?id=<%= pd.getPostId() %>"><%= pd.getTitle() %></a></td>
                        <td><%= pd.getUserName() %></td>
                        <td class="subtle"><%= pd.getRegDate() %></td>
                        <td><button class="btn" onclick="window.adminUI.deletePost('<%= request.getContextPath() %>', <%= pd.getPostId() %>, function(){ location.reload(); })">削除</button></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
            <% } else { %>
                <div class="subtle">最近の投稿はありません。</div>
            <% } %>
        </section>

        <!-- Quick links / notes -->
        <section style="margin-top:16px; display:flex; gap:12px; flex-wrap:wrap;">
            <div class="panel" style="flex:1; min-width:220px;">
                <h3>クイックリンク</h3>
                <ul>
                    <li><a href="<%= request.getContextPath() %>/admin/users">全ユーザー</a></li>
                    <li><a href="<%= request.getContextPath() %>/admin/posts">全投稿</a></li>
                    <li><a href="<%= request.getContextPath() %>/admin/settings">設定</a></li>
                </ul>
            </div>
            <div class="panel" style="flex:1; min-width:240px;">
                <h3>メモ</h3>
                <p class="subtle">ダッシュボードで重要なアラートと統計をすばやく確認できます。グラフなどの視覚化が必要な場合はお知らせください。</p>
            </div>
        </section>

    </div>

</body>
</html>