<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理者 - ユーザー管理</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/kanken.css">
    <style>
        .topbar{display:flex;align-items:center;justify-content:space-between;margin-bottom:12px}.search{display:flex;gap:8px;align-items:center}
        .admin-table {
          width: 100%;
          border-collapse: separate;
          border-spacing: 0;
          background: #fff;
          box-shadow: 0 4px 16px rgba(0,0,0,0.07);
          border-radius: 12px;
          overflow: hidden;
          font-size: 15px;
          margin-top: 8px;
        }
        .admin-table thead th {
          background: linear-gradient(90deg, #e3e7ee 0%, #f5f7fa 100%);
          color: #1a233a;
          font-weight: 800;
          padding: 14px 10px;
          border-bottom: 2.5px solid #cfd8e6;
          text-align: center;
          letter-spacing: 0.03em;
          font-size: 16px;
          box-shadow: 0 2px 4px rgba(0,0,0,0.03);
        }
        .admin-table tbody td {
          padding: 12px 10px;
          border-bottom: 1.5px solid #f0f2f5;
          text-align: center;
          vertical-align: middle;
          font-size: 15px;
        }
        .admin-table tbody tr:nth-child(even) td {
          background: #f7fafd;
        }
        .admin-table tbody tr:hover td {
          background: #eaf3fb;
          transition: background 0.2s;
        }
        .admin-table tbody tr:last-child td {
          border-bottom: none;
        }
        .admin-table .btn {
          font-size: 14px;
          padding: 6px 14px;
          border-radius: 5px;
          border: none;
          background: #e3e7ee;
          color: #222;
          cursor: pointer;
          transition: background 0.2s, box-shadow 0.2s;
          box-shadow: 0 1px 2px rgba(0,0,0,0.04);
          display: flex;
          align-items: center;
          gap: 4px;
        }
        .admin-table .btn:hover {
          background: #d1d8e6;
          box-shadow: 0 2px 6px rgba(0,0,0,0.08);
        }
        .admin-table .btn-danger {
          background: #dc3545 !important;
          color: #fff !important;
          border: 1px solid #b21f2d !important;
        }
        .admin-table .btn-danger:hover {
          background: #b21f2d !important;
        }
        .admin-table .icon {
          font-size: 15px;
          margin-right: 3px;
          vertical-align: middle;
        }
        .admin-table .status-enabled {
          color: #219150;
          font-weight: 700;
        }
        .admin-table .status-disabled {
          color: #d00;
          font-weight: 700;
        }
    </style>
</head>
<body>
    <%@ include file="/WEB-INF/includes/site_header.jsp" %>

    <div style="max-width:1100px;margin:18px auto;">
        <div class="topbar">
            <h1>ユーザー管理</h1>
            <div class="search">
                <form method="get" action="<%= request.getContextPath() %>/admin/users">
                    <input type="text" name="keyword" placeholder="検索（ユーザーID/名前/メール）" value="<%= request.getParameter("keyword") != null ? request.getParameter("keyword") : "" %>">
                    <button class="btn" type="submit">検索</button>
                </form>
                <div style="margin-left:12px; color:var(--text-muted);">
                    合計ユーザー: <strong><%= request.getAttribute("userCount") != null ? request.getAttribute("userCount") : 0 %></strong>
                </div>
            </div>
        </div>

        <% Boolean listError = (Boolean) request.getAttribute("userListError"); %>
        <% List userList = (List) request.getAttribute("userList"); %>
        <% String errorMessage = (String) request.getAttribute("errorMessage"); %>
        <% if (listError != null && listError) { %>
            <div class="panel" style="background-color:#fee; border:1px solid #fcc; padding:12px; margin-bottom:12px; border-radius:4px;">
                <p style="color:#b91c1c; margin:0;">
                    <strong>エラー:</strong> ユーザー一覧の取得中にエラーが発生しました。
                    <% if (errorMessage != null) { %>
                        <br><small><%= errorMessage %></small>
                    <% } %>
                    <br><small>管理者ログを確認してください。</small>
                </p>
            </div>
        <% } %>

        <table class="admin-table" border="0" cellpadding="6" cellspacing="0" style="width:100%; background:#fff; margin-top:8px;">
            <thead>
                <tr><th>ユーザーID</th><th>名前</th><th>メール</th><th>登録日</th><th>管理者</th><th>最終ログイン日</th><th>状態</th><th>操作</th></tr>
            </thead>
            <tbody>
                <% if (userList != null && !userList.isEmpty()) {
                       for (Object o : userList) {
                           model.MemberDTO m = (model.MemberDTO) o; %>
                <tr>
                    <td><%= m.getUserid() %></td>
                    <td><%= m.getUsername() %></td>
                    <td><%= m.getEmail() %></td>
                    <td><%= m.getRegdate() != null ? m.getRegdate().toString() : "-" %></td>
                    <td style="text-align:center;">
                        <% if ("Y".equals(m.getIsAdmin())) { %>
                            <span class="icon" title="관리자">★</span>
                        <% } else { %>
                            <span class="icon" title="일반">☆</span>
                        <% } %>
                        <input type="checkbox" onchange="toggleAdmin('<%= m.getUserid() %>', this)" <%= "Y".equals(m.getIsAdmin()) ? "checked" : "" %>>
                    </td>
                    <td style="text-align:center;"><%= m.getLastLogin() != null ? new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(m.getLastLogin()) : '-' %></td>
                    <td style="text-align:center;">
                        <% if ("N".equalsIgnoreCase(m.getIsActive())) { %>
                            <span class="status-disabled">無効</span>
                        <% } else { %>
                            <span class="status-enabled">有効</span>
                        <% } %>
                    </td>
                    <td style="text-align:center;">
                        <div style="display:flex; gap:8px; justify-content:center; align-items:center;">
                            <% if ("N".equalsIgnoreCase(m.getIsActive())) { %>
                                <button class="btn" onclick="window.adminUI.showConfirm('有効化確認', 'このユーザーを再度有効化しますか？', function(c){ if(c){ window.adminUI.showToast('info','処理中...'); window.adminUI.updateUserStatus('<%= request.getContextPath() %>', '<%= m.getUserid() %>', true, function(success){ if(success){ location.reload(); } else { window.adminUI.showToast('error','更新に失敗しました'); } }); } });">有効化</button>
                            <% } else { %>
                                <button class="btn" onclick="window.adminUI.showConfirm('無効化確認', 'このユーザーを無効化しますか？', function(c){ if(c){ window.adminUI.showToast('info','処理中...'); window.adminUI.updateUserStatus('<%= request.getContextPath() %>', '<%= m.getUserid() %>', false, function(success){ if(success){ location.reload(); } else { window.adminUI.showToast('error','更新に失敗しました'); } }); } });">無効化</button>
                            <% } %>
                            <button class="btn btn-danger" style="background:#dc3545 !important; color:#fff !important; border:1px solid #b21f2d !important; padding:6px 10px;" onclick="confirmDeleteUser('<%= m.getUserid() %>', '<%= m.getUsername() %>')">完全削除</button>
                        </div>
                    </td>
                </tr>
                <%     }
                   } else { %>
                <tr><td colspan="8" style="text-align:center; padding:18px;">ユーザーが存在しません。</td></tr>
                <% } %>
            </tbody>
        </table>

        <p style="margin-top:12px;"><a href="<%= request.getContextPath() %>/admin/dashboard">ダッシュボードに戻る</a></p>
    </div>
    <script>
        // 既存のtoggleAdmin関数はそのままにして、削除用のUIハンドラを追加する
        function toggleAdmin(userId, checkbox) {
            var newIsAdmin = checkbox.checked;
            window.adminUI.showConfirm('確認', (newIsAdmin ? 'このユーザーを管理者にしますか？' : 'このユーザーの管理者権限を剥奪しますか？'), function(confirmed){
                if (!confirmed) {
                    checkbox.checked = !newIsAdmin; // rollback
                    return;
                }
                window.adminUI.updateUserRole('<%= request.getContextPath() %>', userId, newIsAdmin, function(success){
                    if (!success) {
                        checkbox.checked = !newIsAdmin; // rollback on failure
                    } else {
                        window.adminUI.showToast('success', '権限を更新しました');
                    }
                });
            });
        }

        // 永久削除の確認と実行（日本語インターフェース）
        function confirmDeleteUser(userId, userName) {
            var title = '削除確認';
            var msg = 'ユーザー "' + userName + '"（ID: ' + userId + '）を完全に削除しますか？この操作は取り消せません。';
            window.adminUI.showConfirm(title, msg, function(confirmed){
                if (!confirmed) return;
                window.adminUI.showToast('info', '削除中...');
                // 呼び出すエンドポイント: /admin/users/delete (POST)
                window.adminUI.deleteUser('<%= request.getContextPath() %>', userId, function(success){
                    if (success) {
                        window.adminUI.showToast('success', 'ユーザーを削除しました');
                        location.reload();
                    } else {
                        window.adminUI.showToast('error', '削除に失敗しました');
                    }
                });
            });
        }
    </script>
</body>
</html>
