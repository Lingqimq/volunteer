<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.volunteer.model.Volunteer" %>
<%@ page import="java.util.Map" %>
<%@ include file="navbar.jsp" %>
<%
    Map<String, String> userSettings = (Map<String, String>) request.getAttribute("userSettings");
    
    // 设置默认值
    if (userSettings == null) {
        userSettings = new java.util.HashMap<>();
    }
    
    // 获取消息
    String successMessage = (String) session.getAttribute("successMessage");
    String errorMessage = (String) session.getAttribute("errorMessage");
    
    // 清除消息
    session.removeAttribute("successMessage");
    session.removeAttribute("errorMessage");
%>
<html>
<head>
    <title>系统设置 - 志愿者管理系统</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Inter', 'Arial', sans-serif;
            background-color: #f8f9fa;
            color: #333;
            line-height: 1.6;
        }
        
        .container {
            display: flex;
            min-height: 100vh;
        }
        
	    /* 侧边栏样式 - 固定不滚动 */
	    .sidebar {
	        width: 250px;
	        background: linear-gradient(180deg, #3B82F6 0%, #1D4ED8 100%);
	        color: white;
	        padding: 20px 0;
	        box-shadow: 2px 0 10px rgba(0, 0, 0, 0.1);
	        display: flex;
	        flex-direction: column;
	        position: fixed; /* 固定定位 */
	        height: 100vh; /* 全屏高度 */
	        left: 0;
	        top: 0;
	        z-index: 1000; /* 确保侧边栏在其他内容之上 */
	        overflow: hidden; /* 防止侧边栏内部滚动 */
	    }
	    
	    .logo {
	        padding: 0 20px 20px;
	        border-bottom: 1px solid rgba(255, 255, 255, 0.2);
	        margin-bottom: 20px;
	        flex-shrink: 0; /* 防止logo区域被压缩 */
	    }
	    
	    .logo h1 {
	        font-size: 22px;
	        font-weight: 600;
	    }
	    
	    .logo p {
	        font-size: 12px;
	        opacity: 0.8;
	        margin-top: 5px;
	    }
	    
	    .nav-menu {
	        list-style: none;
	        flex: 1; /* 占据剩余空间 */
	        overflow-y: auto; /* 如果导航项太多，允许导航菜单内部滚动 */
	    }
	    
	    /* 自定义导航菜单滚动条 */
	    .nav-menu::-webkit-scrollbar {
	        width: 4px;
	    }
	    
	    .nav-menu::-webkit-scrollbar-track {
	        background: rgba(255, 255, 255, 0.1);
	    }
	    
	    .nav-menu::-webkit-scrollbar-thumb {
	        background: rgba(255, 255, 255, 0.3);
	        border-radius: 2px;
	    }
	    
	    .nav-menu::-webkit-scrollbar-thumb:hover {
	        background: rgba(255, 255, 255, 0.5);
	    }
	    
	    .nav-item {
	        padding: 0;
	        margin: 5px 0;
	        cursor: pointer;
	        transition: background 0.3s;
	        display: flex;
	        align-items: center;
	    }
	    
	    .nav-item.active {
	        background: rgba(255, 255, 255, 0.1);
	        border-left: 4px solid white;
	    }
	    
	    .nav-item:hover {
	        background: rgba(255, 255, 255, 0.1);
	    }
	    
	    .nav-link {
	        color: white;
	        text-decoration: none;
	        display: flex;
	        align-items: center;
	        width: 100%;
	        height: 100%;
	        padding: 12px 20px;
	    }
	    
	    .nav-item i {
	        margin-right: 10px;
	        font-size: 18px;
	        width: 20px;
	        text-align: center;
	    }
	    
	    .user-info {
	        padding: 15px 20px;
	        border-top: 1px solid rgba(255, 255, 255, 0.2);
	        display: flex;
	        align-items: center;
	        flex-shrink: 0; /* 防止用户信息区域被压缩 */
	    }
	    
	    .user-avatar {
	        width: 40px;
	        height: 40px;
	        border-radius: 50%;
	        background: rgba(255, 255, 255, 0.2);
	        display: flex;
	        align-items: center;
	        justify-content: center;
	        margin-right: 10px;
	    }
	    
	    .user-details {
	        flex: 1;
	    }
	    
	    .user-name {
	        font-weight: 500;
	        font-size: 14px;
	    }
	    
	    .user-role {
	        font-size: 12px;
	        opacity: 0.8;
	    }
	    
	    .logout-btn {
	        background: none;
	        border: none;
	        color: white;
	        cursor: pointer;
	        font-size: 16px;
	        padding: 5px;
	        border-radius: 4px;
	        transition: background 0.3s;
	    }
	    
	    .logout-btn:hover {
	        background: rgba(255, 255, 255, 0.1);
	    }
	    
	    /* 主内容区样式 - 可滚动 */
	    .main-content {
	        flex: 1;
	        padding: 30px;
	        overflow-y: auto; /* 允许垂直滚动 */
	        margin-left: 250px; /* 为固定侧边栏留出空间 */
	        height: 100vh; /* 全屏高度 */
	    }
    	.header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }
        
        .page-title h1 {
            color: #1F2937;
            font-size: 28px;
            font-weight: 600;
        }
        
        .page-title p {
            color: #6B7280;
            margin-top: 5px;
        }
        
        /* 设置内容样式 */
        .settings-container {
            display: grid;
            grid-template-columns: 250px 1fr;
            gap: 30px;
        }
        
        /* 设置侧边导航 */
        .settings-nav {
            background: white;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            overflow: hidden;
        }
        
        .settings-nav-item {
            padding: 15px 20px;
            cursor: pointer;
            transition: background 0.3s;
            border-left: 3px solid transparent;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .settings-nav-item.active {
            background: #EFF6FF;
            border-left-color: #3B82F6;
            color: #3B82F6;
            font-weight: 500;
        }
        
        .settings-nav-item:hover {
            background: #F8FAFC;
        }
        
        .settings-nav-item i {
            width: 20px;
            text-align: center;
        }
        
        /* 设置内容区域 */
        .settings-content {
            background: white;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            padding: 30px;
        }
        
        .settings-section {
            display: none;
        }
        
        .settings-section.active {
            display: block;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 25px;
            padding-bottom: 15px;
            border-bottom: 1px solid #E5E7EB;
        }
        
        .form-group {
            margin-bottom: 25px;
        }
        
        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }
        
        label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            color: #374151;
        }
        
        .form-control {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #D1D5DB;
            border-radius: 6px;
            font-size: 14px;
            transition: border-color 0.3s, box-shadow 0.3s;
        }
        
        .form-control:focus {
            outline: none;
            border-color: #3B82F6;
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.1);
        }
        
        .form-control:disabled {
            background: #F9FAFB;
            color: #6B7280;
        }
        
        .form-text {
            color: #6B7280;
            font-size: 13px;
            margin-top: 5px;
        }
        
        .form-actions {
            display: flex;
            gap: 10px;
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid #E5E7EB;
        }
        
        .btn-primary {
            background: #3B82F6;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            transition: background 0.3s;
        }
        
        .btn-primary:hover {
            background: #2563EB;
        }
        
        .btn-secondary {
            background: #6B7280;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            transition: background 0.3s;
        }
        
        .btn-secondary:hover {
            background: #4B5563;
        }
        
        .btn-danger {
            background: #EF4444;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 6px;
            cursor: pointer;
            font-weight: 500;
            transition: background 0.3s;
        }
        
        .btn-danger:hover {
            background: #DC2626;
        }
        
        /* 开关按钮样式 */
        .switch {
            position: relative;
            display: inline-block;
            width: 50px;
            height: 24px;
        }
        
        .switch input {
            opacity: 0;
            width: 0;
            height: 0;
        }
        
        .slider {
            position: absolute;
            cursor: pointer;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background-color: #ccc;
            transition: .4s;
            border-radius: 24px;
        }
        
        .slider:before {
            position: absolute;
            content: "";
            height: 16px;
            width: 16px;
            left: 4px;
            bottom: 4px;
            background-color: white;
            transition: .4s;
            border-radius: 50%;
        }
        
        input:checked + .slider {
            background-color: #3B82F6;
        }
        
        input:checked + .slider:before {
            transform: translateX(26px);
        }
        
        .toggle-label {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 12px 0;
            border-bottom: 1px solid #F3F4F6;
        }
        
        .toggle-text {
            flex: 1;
        }
        
        .toggle-title {
            font-weight: 500;
            color: #374151;
            margin-bottom: 4px;
        }
        
        .toggle-description {
            color: #6B7280;
            font-size: 13px;
        }
        
        /* 卡片样式 */
        .card {
            background: #F8F9FA;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 20px;
            border-left: 4px solid #3B82F6;
        }
        
        .card-title {
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 10px;
        }
        
        .card-content {
            color: #6B7280;
            font-size: 14px;
            line-height: 1.5;
        }
        
        /* 消息提示样式 */
        .alert {
            padding: 15px;
            border-radius: 6px;
            margin-bottom: 20px;
        }
        
        .alert-success {
            background: #D1FAE5;
            color: #065F46;
            border: 1px solid #A7F3D0;
        }
        
        .alert-error {
            background: #FEE2E2;
            color: #991B1B;
            border: 1px solid #FECACA;
        }
        
        /* 危险区域样式 */
        .danger-zone {
            background: #FEF2F2;
            border: 1px solid #FECACA;
            border-radius: 8px;
            padding: 20px;
            margin-top: 30px;
        }
        
        .danger-zone-title {
            color: #DC2626;
            font-weight: 600;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .danger-zone-description {
            color: #991B1B;
            font-size: 14px;
            margin-bottom: 15px;
        }
        
        /* 响应式设计 */
        @media (max-width: 1024px) {
            .settings-container {
                grid-template-columns: 1fr;
            }
            
            .settings-nav {
                display: flex;
                overflow-x: auto;
            }
            
            .settings-nav-item {
                white-space: nowrap;
                border-left: none;
                border-bottom: 3px solid transparent;
            }
            
            .settings-nav-item.active {
                border-left-color: transparent;
                border-bottom-color: #3B82F6;
            }
        }
        
        @media (max-width: 768px) {
            .container {
                flex-direction: column;
            }
            
            .sidebar {
                width: 100%;
                position: static;
            }
            
            .user-info {
                position: static;
                width: 100%;
            }
            
            .main-content {
                padding: 15px;
            }
            
            .form-row {
                grid-template-columns: 1fr;
            }
            
            .settings-content {
                padding: 20px;
            }
        }
        
        @media (max-width: 480px) {
            .header {
                flex-direction: column;
                align-items: flex-start;
            }
        }
    </style>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <div class="container">
        <!-- 固定侧边栏 -->
        <div class="sidebar">
            <div class="logo">
                <h1>志愿者管理系统</h1>
                <p>Volunteer Management System</p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item active" onclick="navigateTo('<%= request.getContextPath() %>/dashboard')">
                    <div class="nav-link">
                        <i class="fas fa-tachometer-alt"></i>
                        <span>仪表盘</span>
                    </div>
                </li>
                <li class="nav-item" onclick="navigateTo('<%= request.getContextPath() %>/activities')">
                    <div class="nav-link">
                        <i class="fas fa-calendar-alt"></i>
                        <span>活动中心</span>
                    </div>
                </li>
                <li class="nav-item" onclick="navigateTo('<%= request.getContextPath() %>/profile')">
                    <div class="nav-link">
                        <i class="fas fa-user"></i>
                        <span>个人资料</span>
                    </div>
                </li>
                <li class="nav-item" onclick="navigateTo('<%= request.getContextPath() %>/service-record')">
                    <div class="nav-link">
                        <i class="fas fa-history"></i>
                        <span>服务记录</span>
                    </div>
                </li>
                <li class="nav-item" onclick="navigateTo('<%= request.getContextPath() %>/settings')">
                    <div class="nav-link">
                        <i class="fas fa-cog"></i>
                        <span>系统设置</span>
                    </div>
                </li>
            </ul>
            
            <div class="user-info">
                <div class="user-avatar">
                    <i class="fas fa-user"></i>
                </div>
                <div class="user-details">
                    <div class="user-name"><%= realName != null ? realName : username %></div>
                    <div class="user-role">志愿者</div>
                </div>
                <div class="logout-btn" onclick="navigateTo('<%= request.getContextPath() %>/logout')">
                    <i class="fas fa-sign-out-alt"></i>
                </div>
            </div>
        </div>
        
        <!-- 主内容区 -->
        <div class="main-content">
            <div class="header">
                <div class="page-title">
                    <h1>系统设置</h1>
                    <p>管理您的账户和系统偏好设置</p>
                </div>
            </div>
            
            <!-- 消息提示 -->
            <% if (successMessage != null) { %>
                <div class="alert alert-success">
                    <i class="fas fa-check-circle"></i> <%= successMessage %>
                </div>
            <% } %>
            
            <% if (errorMessage != null) { %>
                <div class="alert alert-error">
                    <i class="fas fa-exclamation-circle"></i> <%= errorMessage %>
                </div>
            <% } %>
            
            <div class="settings-container">
                <!-- 设置导航 -->
                <div class="settings-nav">
                    <div class="settings-nav-item active" data-section="account">
                        <i class="fas fa-user-cog"></i>
                        <span>账户设置</span>
                    </div>
                    <div class="settings-nav-item" data-section="privacy">
                        <i class="fas fa-shield-alt"></i>
                        <span>隐私设置</span>
                    </div>
                    <div class="settings-nav-item" data-section="notifications">
                        <i class="fas fa-bell"></i>
                        <span>通知偏好</span>
                    </div>
                    <div class="settings-nav-item" data-section="appearance">
                        <i class="fas fa-palette"></i>
                        <span>外观设置</span>
                    </div>
                    <div class="settings-nav-item" data-section="security">
                        <i class="fas fa-lock"></i>
                        <span>安全设置</span>
                    </div>
                    <div class="settings-nav-item" data-section="about">
                        <i class="fas fa-info-circle"></i>
                        <span>关于系统</span>
                    </div>
                </div>
                
                <!-- 设置内容 -->
                <div class="settings-content">
                    <!-- 账户设置 -->
                    <div class="settings-section active" id="account-section">
                        <h2 class="section-title">账户设置</h2>
                        
                        <div class="card">
                            <div class="card-title">基本信息</div>
                            <div class="card-content">
                                管理您的账户基本信息，包括用户名、邮箱和联系信息。
                            </div>
                        </div>
                        
                        <form method="post" action="<%= request.getContextPath() %>/settings">
                            <input type="hidden" name="action" value="updateSettings">
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="username">用户名</label>
                                    <input type="text" id="username" class="form-control" 
                                           value="<%= volunteer.getUsername() %>" disabled>
                                    <div class="form-text">用户名创建后不可修改</div>
                                </div>
                                <div class="form-group">
                                    <label for="email">邮箱地址</label>
                                    <input type="email" id="email" name="email" class="form-control" 
                                           value="<%= volunteer.getEmail() %>" required>
                                </div>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="realName">真实姓名</label>
                                    <input type="text" id="realName" name="realName" class="form-control" 
                                           value="<%= volunteer.getRealName() != null ? volunteer.getRealName() : "" %>">
                                </div>
                                <div class="form-group">
                                    <label for="phone">手机号码</label>
                                    <input type="tel" id="phone" name="phone" class="form-control" 
                                           value="<%= volunteer.getPhone() != null ? volunteer.getPhone() : "" %>">
                                </div>
                            </div>
                            
                            <div class="form-actions">
                                <button type="submit" class="btn-primary">保存更改</button>
                                <button type="reset" class="btn-secondary">重置</button>
                            </div>
                        </form>
                    </div>
                    
                    <!-- 隐私设置 -->
                    <div class="settings-section" id="privacy-section">
                        <h2 class="section-title">隐私设置</h2>
                        
                        <div class="card">
                            <div class="card-title">隐私控制</div>
                            <div class="card-content">
                                管理谁可以查看您的个人信息和活动记录。
                            </div>
                        </div>
                        
                        <form method="post" action="<%= request.getContextPath() %>/settings">
                            <input type="hidden" name="action" value="updateSettings">
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">公开个人资料</div>
                                    <div class="toggle-description">允许其他志愿者查看您的个人资料和服务记录</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="publicProfile" checked>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">显示联系方式</div>
                                    <div class="toggle-description">在个人资料中显示您的邮箱和手机号码</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="showContact" checked>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">显示服务记录</div>
                                    <div class="toggle-description">允许他人查看您的志愿服务历史和成就</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="showServiceRecord" checked>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">参与排行榜</div>
                                    <div class="toggle-description">在志愿者排行榜中显示您的排名</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="showInRanking" checked>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="form-actions">
                                <button type="submit" class="btn-primary">保存隐私设置</button>
                            </div>
                        </form>
                    </div>
                    
                    <!-- 通知偏好 -->
                    <div class="settings-section" id="notifications-section">
                        <h2 class="section-title">通知偏好</h2>
                        
                        <div class="card">
                            <div class="card-title">通知设置</div>
                            <div class="card-content">
                                管理您希望接收的通知类型和方式。
                            </div>
                        </div>
                        
                        <form method="post" action="<%= request.getContextPath() %>/settings">
                            <input type="hidden" name="action" value="updateNotification">
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">邮件通知</div>
                                    <div class="toggle-description">通过电子邮件接收重要通知和活动更新</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="emailNotifications" 
                                           <%= "true".equals(userSettings.get("emailNotifications")) ? "checked" : "" %>>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">短信通知</div>
                                    <div class="toggle-description">通过短信接收紧急通知和活动提醒</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="smsNotifications" 
                                           <%= "true".equals(userSettings.get("smsNotifications")) ? "checked" : "" %>>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">活动提醒</div>
                                    <div class="toggle-description">在活动开始前接收提醒通知</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="activityReminders" 
                                           <%= "true".equals(userSettings.get("activityReminders")) ? "checked" : "" %>>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">新活动通知</div>
                                    <div class="toggle-description">当有新活动发布时接收通知</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="newActivityNotifications" checked>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">志愿服务报告</div>
                                    <div class="toggle-description">定期接收您的志愿服务统计报告</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="serviceReports" checked>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="toggle-label">
                                <div class="toggle-text">
                                    <div class="toggle-title">系统公告</div>
                                    <div class="toggle-description">接收系统更新和维护通知</div>
                                </div>
                                <label class="switch">
                                    <input type="checkbox" name="systemAnnouncements" checked>
                                    <span class="slider"></span>
                                </label>
                            </div>
                            
                            <div class="form-actions">
                                <button type="submit" class="btn-primary">保存通知设置</button>
                            </div>
                        </form>
                    </div>
                    
                    <!-- 外观设置 -->
                    <div class="settings-section" id="appearance-section">
                        <h2 class="section-title">外观设置</h2>
                        
                        <div class="card">
                            <div class="card-title">界面个性化</div>
                            <div class="card-content">
                                自定义系统的外观和显示方式，使其更符合您的使用习惯。
                            </div>
                        </div>
                        
                        <form method="post" action="<%= request.getContextPath() %>/settings">
                            <input type="hidden" name="action" value="updateSettings">
                            
                            <div class="form-group">
                                <label for="theme">主题模式</label>
                                <select id="theme" name="theme" class="form-control">
                                    <option value="light" <%= "light".equals(userSettings.get("theme")) ? "selected" : "" %>>浅色主题</option>
                                    <option value="dark" <%= "dark".equals(userSettings.get("theme")) ? "selected" : "" %>>深色主题</option>
                                    <option value="auto">跟随系统</option>
                                </select>
                                <div class="form-text">选择您偏好的界面颜色主题</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="language">语言设置</label>
                                <select id="language" name="language" class="form-control">
                                    <option value="zh-CN" <%= "zh-CN".equals(userSettings.get("language")) ? "selected" : "" %>>简体中文</option>
                                    <option value="en-US">English</option>
                                    <option value="zh-TW">繁體中文</option>
                                </select>
                                <div class="form-text">选择系统显示语言</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="timezone">时区设置</label>
                                <select id="timezone" name="timezone" class="form-control">
                                    <option value="Asia/Shanghai" <%= "Asia/Shanghai".equals(userSettings.get("timezone")) ? "selected" : "" %>>北京时间 (UTC+8)</option>
                                    <option value="America/New_York">纽约时间 (UTC-5)</option>
                                    <option value="Europe/London">伦敦时间 (UTC+0)</option>
                                    <option value="Asia/Tokyo">东京时间 (UTC+9)</option>
                                </select>
                                <div class="form-text">设置您所在的时区，确保活动时间显示正确</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="density">界面密度</label>
                                <select id="density" name="density" class="form-control">
                                    <option value="comfortable">舒适</option>
                                    <option value="compact" selected>紧凑</option>
                                    <option value="spacious">宽松</option>
                                </select>
                                <div class="form-text">控制界面元素的间距和大小</div>
                            </div>
                            
                            <div class="form-actions">
                                <button type="submit" class="btn-primary">保存外观设置</button>
                            </div>
                        </form>
                    </div>
                    
                    <!-- 安全设置 -->
                    <div class="settings-section" id="security-section">
                        <h2 class="section-title">安全设置</h2>
                        
                        <div class="card">
                            <div class="card-title">账户安全</div>
                            <div class="card-content">
                                保护您的账户安全，定期更新密码并启用双重验证。
                            </div>
                        </div>
                        
                        <form method="post" action="<%= request.getContextPath() %>/settings" id="passwordForm">
                            <input type="hidden" name="action" value="updatePassword">
                            
                            <div class="form-group">
                                <label for="currentPassword">当前密码</label>
                                <input type="password" id="currentPassword" name="currentPassword" class="form-control" required>
                            </div>
                            
                            <div class="form-group">
                                <label for="newPassword">新密码</label>
                                <input type="password" id="newPassword" name="newPassword" class="form-control" required>
                                <div class="form-text">密码至少8位，包含字母和数字</div>
                            </div>
                            
                            <div class="form-group">
                                <label for="confirmPassword">确认新密码</label>
                                <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" required>
                            </div>
                            
                            <div class="form-actions">
                                <button type="submit" class="btn-primary">更新密码</button>
                            </div>
                        </form>
                        
                        <div class="toggle-label">
                            <div class="toggle-text">
                                <div class="toggle-title">双重验证</div>
                                <div class="toggle-description">启用后，登录时需要输入手机验证码</div>
                            </div>
                            <label class="switch">
                                <input type="checkbox" name="twoFactorAuth">
                                <span class="slider"></span>
                            </label>
                        </div>
                        
                        <div class="toggle-label">
                            <div class="toggle-text">
                                <div class="toggle-title">登录通知</div>
                                <div class="toggle-description">当有新设备登录您的账户时发送通知</div>
                            </div>
                            <label class="switch">
                                <input type="checkbox" name="loginAlerts" checked>
                                <span class="slider"></span>
                            </label>
                        </div>
                        
                        <!-- 危险区域 -->
                        <div class="danger-zone">
                            <div class="danger-zone-title">
                                <i class="fas fa-exclamation-triangle"></i>
                                <span>危险操作</span>
                            </div>
                            <div class="danger-zone-description">
                                这些操作可能会永久删除您的数据或影响账户使用，请谨慎操作。
                            </div>
                            <button type="button" class="btn-danger" onclick="showDeleteAccountModal()">
                                <i class="fas fa-trash-alt"></i> 删除账户
                            </button>
                        </div>
                    </div>
                    
                    <!-- 关于系统 -->
                    <div class="settings-section" id="about-section">
                        <h2 class="section-title">关于系统</h2>
                        
                        <div class="card">
                            <div class="card-title">志愿者管理系统</div>
                            <div class="card-content">
                                一个专为志愿者组织设计的综合管理平台，帮助您更好地参与和管理志愿服务活动。
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label>版本信息</label>
                            <div class="form-control" style="background: #F8F9FA;">
                                v2.1.0 (Build 20231115)
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label>最后更新</label>
                            <div class="form-control" style="background: #F8F9FA;">
                                2023年11月15日
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label>技术支持</label>
                            <div class="form-control" style="background: #F8F9FA;">
                                support@volunteer.org
                            </div>
                        </div>
                        
                        <div class="form-group">
                            <label>用户协议</label>
                            <div>
                                <a href="#" style="color: #3B82F6; text-decoration: none;">查看用户协议</a> | 
                                <a href="#" style="color: #3B82F6; text-decoration: none;">隐私政策</a>
                            </div>
                        </div>
                        
                        <div class="form-actions">
                            <button type="button" class="btn-secondary" onclick="checkForUpdates()">
                                <i class="fas fa-sync-alt"></i> 检查更新
                            </button>
                            <button type="button" class="btn-primary" onclick="exportAllData()">
                                <i class="fas fa-download"></i> 导出所有数据
                            </button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 删除账户确认模态框 -->
    <div id="deleteAccountModal" style="display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.5); z-index: 1000; align-items: center; justify-content: center;">
        <div style="background: white; padding: 30px; border-radius: 10px; width: 90%; max-width: 500px;">
            <h3 style="color: #DC2626; margin-bottom: 15px; display: flex; align-items: center; gap: 10px;">
                <i class="fas fa-exclamation-triangle"></i>
                确认删除账户
            </h3>
            <p style="color: #6B7280; margin-bottom: 20px; line-height: 1.5;">
                此操作将永久删除您的账户和所有相关数据，包括服务记录、成就徽章等。此操作不可撤销，请谨慎操作。
            </p>
            <div style="display: flex; gap: 10px; justify-content: flex-end;">
                <button type="button" class="btn-secondary" onclick="hideDeleteAccountModal()">取消</button>
                <button type="button" class="btn-danger" onclick="deleteAccount()">确认删除</button>
            </div>
        </div>
    </div>

    <script>
        // 设置导航切换
        document.addEventListener('DOMContentLoaded', function() {
            // 设置导航项点击事件
            document.querySelectorAll('.settings-nav-item').forEach(item => {
                item.addEventListener('click', function() {
                    const sectionId = this.getAttribute('data-section');
                    
                    // 更新导航激活状态
                    document.querySelectorAll('.settings-nav-item').forEach(nav => {
                        nav.classList.remove('active');
                    });
                    this.classList.add('active');
                    
                    // 显示对应的设置部分
                    document.querySelectorAll('.settings-section').forEach(section => {
                        section.classList.remove('active');
                    });
                    document.getElementById(sectionId + '-section').classList.add('active');
                });
            });
            
            // 设置当前导航项激活状态
            const currentPage = window.location.pathname;
            document.querySelectorAll('.nav-item a').forEach(link => {
                if (link.getAttribute('href') === currentPage) {
                    link.parentElement.classList.add('active');
                }
            });
            
            // 密码表单验证
            const passwordForm = document.getElementById('passwordForm');
            if (passwordForm) {
                passwordForm.addEventListener('submit', function(e) {
                    const newPassword = document.getElementById('newPassword').value;
                    const confirmPassword = document.getElementById('confirmPassword').value;
                    
                    if (newPassword !== confirmPassword) {
                        e.preventDefault();
                        alert('新密码和确认密码不一致！');
                        return false;
                    }
                    
                    if (newPassword.length < 8) {
                        e.preventDefault();
                        alert('密码长度至少8位！');
                        return false;
                    }
                    
                    return true;
                });
            }
        });
        
        // 显示删除账户确认模态框
        function showDeleteAccountModal() {
            document.getElementById('deleteAccountModal').style.display = 'flex';
        }
        
        // 隐藏删除账户确认模态框
        function hideDeleteAccountModal() {
            document.getElementById('deleteAccountModal').style.display = 'none';
        }
        
        // 删除账户
        function deleteAccount() {
            if (confirm('确定要永久删除您的账户吗？此操作不可撤销！')) {
                // 在实际项目中，这里会调用后端API删除账户
                alert('账户删除功能开发中...');
                hideDeleteAccountModal();
            }
        }
        
        // 检查更新
        function checkForUpdates() {
            alert('已是最新版本！');
        }
        
        // 导出所有数据
        function exportAllData() {
            alert('数据导出功能开发中...');
        }
    </script>
</body>
</html>