<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="path" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理者パネル - <c:out value="${param.title}" default="Kanken Admin" /></title>
    
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@400;500;700&display=swap" rel="stylesheet">
    
    <style>
        :root {
            --sidebar-width: 260px;
            --header-height: 70px;
            --primary-color: #4361ee;
            --bg-light: #f8f9fa;
            --sidebar-bg: #1e1e2d;
            --sidebar-hover: rgba(255, 255, 255, 0.08);
            --text-muted: #6c757d;
            --card-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Noto Sans JP', sans-serif;
            background-color: var(--bg-light);
            color: #333;
            overflow-x: hidden;
        }

        /* Layout Structure */
        .admin-wrapper {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar Style */
        .admin-sidebar {
            width: var(--sidebar-width);
            background-color: var(--sidebar-bg);
            color: #a2a3b7;
            position: fixed;
            height: 100vh;
            left: 0;
            top: 0;
            transition: transform 0.3s ease;
            z-index: 1000;
            display: flex;
            flex-direction: column;
        }

        .admin-sidebar .logo {
            padding: 30px 25px;
            font-size: 1.5rem;
            font-weight: 700;
            color: #fff;
            border-bottom: 1px solid rgba(255,255,255,0.05);
        }

        .menu-list {
            padding: 20px 0;
            flex-grow: 1;
        }

        .menu-item {
            padding: 15px 25px;
            display: flex;
            align-items: center;
            color: #a2a3b7;
            text-decoration: none;
            transition: all 0.2s ease;
            border-left: 4px solid transparent;
        }

        .menu-item i {
            width: 25px;
            font-size: 1.1rem;
            margin-right: 12px;
        }

        .menu-item:hover, .menu-item.active {
            background-color: var(--sidebar-hover);
            color: #fff;
            border-left-color: var(--primary-color);
        }

        .logout-section {
            padding: 20px;
            border-top: 1px solid rgba(255,255,255,0.05);
        }

        /* Main Content Style */
        .main-container {
            flex: 1;
            margin-left: var(--sidebar-width);
            display: flex;
            flex-direction: column;
            transition: margin-left 0.3s ease;
        }

        .top-nav {
            height: var(--header-height);
            background: #fff;
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 0 30px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.02);
            position: sticky;
            top: 0;
            z-index: 900;
        }

        .content-area {
            padding: 30px;
        }

        /* Dashboard Components */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: #fff;
            padding: 25px;
            border-radius: 12px;
            box-shadow: var(--card-shadow);
            display: flex;
            align-items: center;
        }

        .stat-icon {
            width: 50px;
            height: 50px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            margin-right: 15px;
        }

        .blue-icon { background: rgba(67, 97, 238, 0.1); color: var(--primary-color); }
        .green-icon { background: rgba(40, 167, 69, 0.1); color: #28a745; }

        .stat-info h3 { font-size: 0.9rem; color: var(--text-muted); margin-bottom: 5px; }
        .stat-info .value { font-size: 1.6rem; font-weight: 700; }

        /* Table Style */
        .data-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: var(--card-shadow);
            overflow: hidden;
        }

        .card-header {
            padding: 20px 25px;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .table-responsive { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; }
        th { background: #fcfcfd; padding: 15px 25px; text-align: left; font-size: 0.85rem; color: var(--text-muted); text-transform: uppercase; }
        td { padding: 18px 25px; border-bottom: 1px solid #f1f1f1; font-size: 0.95rem; }

        .badge {
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
        }
        .badge-success { background: #e8f5e9; color: #2e7d32; }

        /* Responsive Mobile */
        @media (max-width: 992px) {
            .admin-sidebar { transform: translateX(-100%); }
            .admin-sidebar.active { transform: translateX(0); }
            .main-container { margin-left: 0; }
            .menu-toggle { display: block !important; }
        }

        .menu-toggle { display: none; background: none; border: none; font-size: 1.5rem; cursor: pointer; }
    </style>
</head>
<body>

    <div class="admin-wrapper">
        <aside class="admin-sidebar" id="sidebar">
            <div class="logo">
                <i class="fas fa-shield-halved"></i> KANKEN Admin
            </div>
            <nav class="menu-list">
                <a href="${path}/admin/dashboard" class="menu-item ${param.active == 'dashboard' ? 'active' : ''}">
                    <i class="fas fa-chart-line"></i> ダッシュボード
                </a>
                <a href="${path}/admin/users" class="menu-item ${param.active == 'users' ? 'active' : ''}">
                    <i class="fas fa-users"></i> ユーザー管理
                </a>
                <a href="${path}/admin/posts" class="menu-item ${param.active == 'posts' ? 'active' : ''}">
                    <i class="fas fa-file-alt"></i> 投稿管理
                </a>
                <a href="${path}/admin/settings" class="menu-item ${param.active == 'settings' ? 'active' : ''}">
                    <i class="fas fa-cog"></i> システム設定
                </a>
            </nav>
            <div class="logout-section">
                <a href="${path}/kanken.jsp" class="menu-item">
                    <i class="fas fa-sign-out-alt"></i> サイトに戻る
                </a>
            </div>
        </aside>

        <main class="main-container">
            <header class="top-nav">
                <button class="menu-toggle" id="toggleBtn">
                    <i class="fas fa-bars"></i>
                </button>
                <div class="header-title">
                    <h2 style="font-size: 1.2rem;"><c:out value="${param.title}" default="ダッシュボード" /></h2>
                </div>
                <div class="user-profile">
                    <span style="font-size: 0.9rem; color: var(--text-muted);">管理者 様</span>
                </div>
            </header>

            <section class="content-area">
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-icon blue-icon"><i class="fas fa-user-plus"></i></div>
                        <div class="stat-info">
                            <h3>新規ユーザー</h3>
                            <div class="value">1,248</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon green-icon"><i class="fas fa-shopping-cart"></i></div>
                        <div class="stat-info">
                            <h3>本日の売上</h3>
                            <div class="value">¥45,000</div>
                        </div>
                    </div>
                </div>

                <div class="data-card">
                    <div class="card-header">
                        <h3 style="font-size: 1.1rem;">最近の登録ユーザー</h3>
                        <button class="menu-toggle" style="display:block; font-size: 1rem; color: var(--primary-color);">すべて見る</button>
                    </div>
                    <div class="table-responsive">
                        <table>
                            <thead>
                                <tr>
                                    <th>ユーザー名</th>
                                    <th>メールアドレス</th>
                                    <th>登録日</th>
                                    <th>ステータス</th>
                                    <th>操作</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td>田中 太郎</td>
                                    <td>tanaka@example.com</td>
                                    <td>2023.10.25</td>
                                    <td><span class="badge badge-success">有効</span></td>
                                    <td><button class="btn-sm" style="border:1px solid #ddd; background:none; cursor:pointer; border-radius:4px;">編集</button></td>
                                </tr>
                                </tbody>
                        </table>
                    </div>
                </div>
            </section>
        </main>
    </div>

    <script>
        // 모바일 사이드바 토글
        const sidebar = document.getElementById('sidebar');
        const toggleBtn = document.getElementById('toggleBtn');

        toggleBtn.addEventListener('click', () => {
            sidebar.classList.toggle('active');
        });

        // 외부 클릭 시 사이드바 닫기 (모바일 전용)
        document.addEventListener('click', (e) => {
            if (window.innerWidth <= 992) {
                if (!sidebar.contains(e.target) && !toggleBtn.contains(e.target)) {
                    sidebar.classList.remove('active');
                }
            }
        });
    </script>
</body>
</html>