<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.volunteer.model.Volunteer" %>
<%@ page import="com.volunteer.model.ServiceRecord" %>
<%@ page import="com.volunteer.model.Badge" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ include file="navbar.jsp" %>
<%
    List<ServiceRecord> serviceRecords = (List<ServiceRecord>) request.getAttribute("serviceRecords");
    List<String> skills = (List<String>) request.getAttribute("skills");
    List<Badge> badges = (List<Badge>) request.getAttribute("badges");
    Double totalServiceHours = (Double) request.getAttribute("totalServiceHours");
    Integer activityCount = (Integer) request.getAttribute("activityCount");
    String volunteerLevel = (String) request.getAttribute("volunteerLevel");
    
    // 设置默认值
    if (totalServiceHours == null) totalServiceHours = 0.0;
    if (activityCount == null) activityCount = 0;
    if (volunteerLevel == null) volunteerLevel = "新星志愿者";
    if (skills == null) skills = java.util.Collections.emptyList();
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat datetimeFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");
    
    // 获取消息
    String successMessage = (String) session.getAttribute("successMessage");
    String errorMessage = (String) session.getAttribute("errorMessage");
    
    // 清除消息
    session.removeAttribute("successMessage");
    session.removeAttribute("errorMessage");
%>
<html>
<head>
    <title>个人资料 - 志愿者管理系统</title>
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
	    
        /* 主内容区样式 */
        .main-content {
            flex: 1;
            padding: 30px;
            overflow-y: auto;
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
        
        /* 个人资料布局 */
        .profile-layout {
            display: grid;
            grid-template-columns: 280px 1fr;
            gap: 30px;
        }
        
        /* 左侧用户面板 */
        .user-panel {
            background: white;
            border-radius: 12px;
            padding: 25px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            text-align: center;
        }
        
        .user-avatar-large {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            background: linear-gradient(135deg, #3B82F6 0%, #1D4ED8 100%);
            margin: 0 auto 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 36px;
            position: relative;
            overflow: hidden;
        }
        
        .avatar-upload {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            background: rgba(0, 0, 0, 0.7);
            color: white;
            padding: 8px;
            font-size: 12px;
            opacity: 0;
            transition: opacity 0.3s;
        }
        
        .user-avatar-large:hover .avatar-upload {
            opacity: 1;
        }
        
        .user-name-large {
            font-size: 20px;
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 5px;
        }
        
        .user-level {
            display: inline-block;
            background: #F59E0B;
            color: white;
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 500;
            margin-bottom: 20px;
        }
        
        .user-id {
            color: #6B7280;
            font-size: 14px;
            margin-bottom: 20px;
        }
        
        .stats-cards {
            display: flex;
            flex-direction: column;
            gap: 15px;
        }
        
        .stat-card {
            background: #F8F9FA;
            border-radius: 8px;
            padding: 15px;
            text-align: center;
        }
        
        .stat-value {
            font-size: 24px;
            font-weight: 700;
            color: #3B82F6;
            margin-bottom: 5px;
        }
        
        .stat-label {
            color: #6B7280;
            font-size: 12px;
        }
        
        /* 右侧内容区 */
        .content-panel {
            background: white;
            border-radius: 12px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            overflow: hidden;
        }
        
        /* 标签页导航 */
        .tab-navigation {
            display: flex;
            background: #F8F9FA;
            border-bottom: 1px solid #E5E7EB;
        }
        
        .tab-item {
            padding: 15px 25px;
            cursor: pointer;
            transition: all 0.3s;
            border-bottom: 3px solid transparent;
            font-weight: 500;
            color: #6B7280;
        }
        
        .tab-item.active {
            color: #3B82F6;
            border-bottom-color: #3B82F6;
            background: white;
        }
        
        .tab-item:hover {
            color: #3B82F6;
            background: rgba(59, 130, 246, 0.05);
        }
        
        /* 标签页内容 */
        .tab-content {
            padding: 0;
        }
        
        .tab-pane {
            display: none;
            padding: 30px;
        }
        
        .tab-pane.active {
            display: block;
        }
        
        .section-title {
            font-size: 18px;
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        
        .edit-btn {
            background: #3B82F6;
            color: white;
            border: none;
            padding: 8px 16px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            transition: background 0.3s;
        }
        
        .edit-btn:hover {
            background: #2563EB;
        }
        
        /* 基本信息表单 */
        .form-group {
            margin-bottom: 20px;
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
            transition: border-color 0.3s;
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
        
        .form-actions {
            display: flex;
            gap: 10px;
            margin-top: 30px;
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
        
        /* 技能标签 */
        .skills-container {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-bottom: 20px;
        }
        
        .skill-tag {
            background: #EFF6FF;
            color: #1E40AF;
            padding: 6px 12px;
            border-radius: 16px;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 5px;
        }
        
        .skill-tag .remove {
            cursor: pointer;
            color: #6B7280;
        }
        
        .skill-tag .remove:hover {
            color: #EF4444;
        }
        
        .skills-edit {
            background: #F8F9FA;
            padding: 20px;
            border-radius: 8px;
        }
        
        .skills-input {
            display: flex;
            gap: 10px;
            margin-bottom: 15px;
        }
        
        .skills-input select,
        .skills-input input {
            flex: 1;
            padding: 8px 12px;
            border: 1px solid #D1D5DB;
            border-radius: 6px;
        }
        
        .available-skills {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }
        
        .available-skill {
            background: #F3F4F6;
            color: #374151;
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 12px;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .available-skill:hover {
            background: #E5E7EB;
        }
        
        /* 服务记录时间线 */
        .timeline {
            position: relative;
            padding-left: 30px;
        }
        
        .timeline::before {
            content: '';
            position: absolute;
            left: 15px;
            top: 0;
            bottom: 0;
            width: 2px;
            background: #E5E7EB;
        }
        
        .timeline-item {
            position: relative;
            margin-bottom: 30px;
        }
        
        .timeline-marker {
            position: absolute;
            left: -30px;
            top: 0;
            width: 16px;
            height: 16px;
            border-radius: 50%;
            background: #3B82F6;
            border: 3px solid white;
            box-shadow: 0 0 0 3px #E5E7EB;
        }
        
        .timeline-content {
            background: #F8F9FA;
            border-radius: 8px;
            padding: 20px;
            border-left: 4px solid #3B82F6;
        }
        
        .timeline-date {
            color: #6B7280;
            font-size: 14px;
            margin-bottom: 5px;
        }
        
        .timeline-title {
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 8px;
        }
        
        .timeline-details {
            display: flex;
            gap: 20px;
            color: #6B7280;
            font-size: 14px;
        }
        
        .timeline-detail {
            display: flex;
            align-items: center;
            gap: 5px;
        }
        
        /* 成就徽章 */
        .badges-container {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
            gap: 20px;
        }
        
        .badge-card {
            text-align: center;
            padding: 20px;
            border-radius: 12px;
            background: #F8F9FA;
            transition: transform 0.3s, box-shadow 0.3s;
        }
        
        .badge-card.earned {
            background: white;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
        }
        
        .badge-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 15px rgba(0, 0, 0, 0.1);
        }
        
        .badge-card.locked {
            opacity: 0.5;
        }
        
        .badge-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: linear-gradient(135deg, #3B82F6 0%, #1D4ED8 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            color: white;
            font-size: 24px;
        }
        
        .badge-icon.common {
            background: linear-gradient(135deg, #10B981 0%, #047857 100%);
        }
        
        .badge-icon.rare {
            background: linear-gradient(135deg, #F59E0B 0%, #D97706 100%);
        }
        
        .badge-icon.epic {
            background: linear-gradient(135deg, #8B5CF6 0%, #7C3AED 100%);
        }
        
        .badge-icon.legendary {
            background: linear-gradient(135deg, #EC4899 0%, #DB2777 100%);
        }
        
        .badge-name {
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 8px;
        }
        
        .badge-desc {
            color: #6B7280;
            font-size: 12px;
            line-height: 1.4;
        }
        
        .badge-status {
            margin-top: 10px;
            font-size: 11px;
            padding: 2px 8px;
            border-radius: 10px;
            display: inline-block;
        }
        
        .badge-status.earned {
            background: #D1FAE5;
            color: #065F46;
        }
        
        .badge-status.locked {
            background: #FEF3C7;
            color: #92400E;
        }
        
        /* 消息提示 */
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
        
        /* 空状态 */
        .empty-state {
            text-align: center;
            padding: 40px 20px;
            color: #6B7280;
        }
        
        .empty-state i {
            font-size: 48px;
            color: #D1D5DB;
            margin-bottom: 15px;
        }
        
        /* 响应式设计 */
        @media (max-width: 1024px) {
            .profile-layout {
                grid-template-columns: 1fr;
            }
            
            .user-panel {
                order: 2;
            }
            
            .content-panel {
                order: 1;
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
            
            .tab-navigation {
                flex-wrap: wrap;
            }
            
            .tab-item {
                flex: 1;
                min-width: 120px;
                text-align: center;
            }
            
            .form-row {
                grid-template-columns: 1fr;
            }
            
            .badges-container {
                grid-template-columns: repeat(auto-fill, minmax(130px, 1fr));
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
                    <h1>个人资料与履历</h1>
                    <p>管理您的个人信息、技能和服务记录</p>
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
            
            <div class="profile-layout">
                <!-- 左侧用户信息面板 -->
                <div class="user-panel">
                    <div class="user-avatar-large">
                        <i class="fas fa-user"></i>
                        <div class="avatar-upload">更换头像</div>
                    </div>
                    
                    <div class="user-name-large"><%= volunteer.getRealName() != null ? volunteer.getRealName() : volunteer.getUsername() %></div>
                    <div class="user-level"><%= volunteerLevel %></div>
                    <div class="user-id">志愿者ID: <%= volunteer.getId() %></div>
                    
                    <div class="stats-cards">
                        <div class="stat-card">
                            <div class="stat-value"><%= String.format("%.1f", totalServiceHours) %>h</div>
                            <div class="stat-label">总服务时长</div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-value"><%= activityCount %></div>
                            <div class="stat-label">参与活动数</div>
                        </div>
                        <div class="stat-card">
                            <div class="stat-value">
                                <% 
                                    long earnedBadges = badges.stream().filter(Badge::isEarned).count();
                                %>
                                <%= earnedBadges %>
                            </div>
                            <div class="stat-label">获得徽章</div>
                        </div>
                    </div>
                </div>
                
                <!-- 右侧内容面板 -->
                <div class="content-panel">
                    <!-- 标签页导航 -->
                    <div class="tab-navigation">
                        <div class="tab-item active" data-tab="basic-info">
                            <i class="fas fa-user-circle"></i> 基本信息
                        </div>
                        <div class="tab-item" data-tab="skills">
                            <i class="fas fa-tools"></i> 技能与兴趣
                        </div>
                        <div class="tab-item" data-tab="service-record">
                            <i class="fas fa-history"></i> 服务记录
                        </div>
                        <div class="tab-item" data-tab="badges">
                            <i class="fas fa-award"></i> 成就徽章
                        </div>
                    </div>
                    
                    <!-- 标签页内容 -->
                    <div class="tab-content">
                        <!-- 基本信息标签页 -->
                        <div class="tab-pane active" id="basic-info">
                            <div class="section-title">
                                <span>个人信息</span>
                                <button class="edit-btn" onclick="toggleEditMode('basic-info')">
                                    <i class="fas fa-edit"></i> 编辑信息
                                </button>
                            </div>
                            
                            <form id="basic-info-form" method="post" action="<%= request.getContextPath() %>/profile">
                                <input type="hidden" name="action" value="updateProfile">
                                
                                <div class="form-row">
                                    <div class="form-group">
                                        <label for="username">用户名</label>
                                        <input type="text" id="username" class="form-control" 
                                               value="<%= volunteer.getUsername() %>" disabled>
                                    </div>
                                    <div class="form-group">
                                        <label for="realName">真实姓名 *</label>
                                        <input type="text" id="realName" name="realName" class="form-control" 
                                               value="<%= volunteer.getRealName() != null ? volunteer.getRealName() : "" %>" 
                                               required disabled>
                                    </div>
                                </div>
                                
                                <div class="form-row">
                                    <div class="form-group">
                                        <label for="phone">手机号码</label>
                                        <input type="tel" id="phone" name="phone" class="form-control" 
                                               value="<%= volunteer.getPhone() != null ? volunteer.getPhone() : "" %>" 
                                               disabled>
                                    </div>
                                    <div class="form-group">
                                        <label for="email">邮箱地址 *</label>
                                        <input type="email" id="email" name="email" class="form-control" 
                                               value="<%= volunteer.getEmail() %>" required disabled>
                                    </div>
                                </div>
                                
                                <div class="form-group">
                                    <label for="registerTime">注册时间</label>
                                    <input type="text" id="registerTime" class="form-control" 
                                           value="<%= volunteer.getRegisterTime() != null ? datetimeFormat.format(volunteer.getRegisterTime()) : "" %>" 
                                           disabled>
                                </div>
                                
                                <div class="form-actions" id="basic-info-actions" style="display: none;">
                                    <button type="submit" class="btn-primary">保存更改</button>
                                    <button type="button" class="btn-secondary" onclick="toggleEditMode('basic-info')">取消</button>
                                </div>
                            </form>
                        </div>
                        
                        <!-- 技能与兴趣标签页 -->
                        <div class="tab-pane" id="skills">
                            <div class="section-title">
                                <span>我的技能</span>
                                <button class="edit-btn" onclick="toggleEditMode('skills')">
                                    <i class="fas fa-edit"></i> 编辑技能
                                </button>
                            </div>
                            
                            <div class="skills-container" id="skills-display">
                                <% for (String skill : skills) { %>
                                    <div class="skill-tag">
                                        <span><%= skill %></span>
                                    </div>
                                <% } %>
                                
                                <% if (skills.isEmpty()) { %>
                                    <div class="empty-state">
                                        <i class="fas fa-tools"></i>
                                        <p>暂无技能信息</p>
                                    </div>
                                <% } %>
                            </div>
                            
                            <div class="skills-edit" id="skills-edit" style="display: none;">
                                <form id="skills-form" method="post" action="<%= request.getContextPath() %>/profile">
                                    <input type="hidden" name="action" value="updateSkills">
                                    
                                    <div class="skills-input">
                                        <select id="skill-select">
                                            <option value="">选择技能...</option>
                                            <option value="急救知识">急救知识</option>
                                            <option value="外语能力">外语能力</option>
                                            <option value="组织协调">组织协调</option>
                                            <option value="沟通表达">沟通表达</option>
                                            <option value="团队合作">团队合作</option>
                                            <option value="项目管理">项目管理</option>
                                            <option value="教学培训">教学培训</option>
                                            <option value="心理咨询">心理咨询</option>
                                            <option value="医疗护理">医疗护理</option>
                                            <option value="环境保护">环境保护</option>
                                            <option value="动物保护">动物保护</option>
                                            <option value="儿童教育">儿童教育</option>
                                            <option value="老年关怀">老年关怀</option>
                                        </select>
                                        <input type="text" id="custom-skill" placeholder="或输入自定义技能">
                                        <button type="button" class="btn-primary" onclick="addSkill()">添加</button>
                                    </div>
                                    
                                    <div class="available-skills">
                                        <div class="available-skill" onclick="selectSkill('急救知识')">急救知识</div>
                                        <div class="available-skill" onclick="selectSkill('外语能力')">外语能力</div>
                                        <div class="available-skill" onclick="selectSkill('组织协调')">组织协调</div>
                                        <div class="available-skill" onclick="selectSkill('沟通表达')">沟通表达</div>
                                        <div class="available-skill" onclick="selectSkill('团队合作')">团队合作</div>
                                        <div class="available-skill" onclick="selectSkill('项目管理')">项目管理</div>
                                        <div class="available-skill" onclick="selectSkill('教学培训')">教学培训</div>
                                        <div class="available-skill" onclick="selectSkill('心理咨询')">心理咨询</div>
                                        <div class="available-skill" onclick="selectSkill('医疗护理')">医疗护理</div>
                                        <div class="available-skill" onclick="selectSkill('环境保护')">环境保护</div>
                                        <div class="available-skill" onclick="selectSkill('动物保护')">动物保护</div>
                                        <div class="available-skill" onclick="selectSkill('儿童教育')">儿童教育</div>
                                        <div class="available-skill" onclick="selectSkill('老年关怀')">老年关怀</div>
                                    </div>
                                    
                                    <div class="form-actions">
                                        <button type="submit" class="btn-primary">保存技能</button>
                                        <button type="button" class="btn-secondary" onclick="toggleEditMode('skills')">取消</button>
                                    </div>
                                </form>
                            </div>
                        </div>
                        
                        <!-- 服务记录标签页 -->
                        <div class="tab-pane" id="service-record">
                            <div class="section-title">
                                <span>服务记录</span>
                                <div>
                                    <select id="year-filter" onchange="filterTimeline()" style="padding: 5px 10px; border: 1px solid #D1D5DB; border-radius: 4px;">
                                        <option value="all">全部时间</option>
                                        <option value="2023">2023年</option>
                                        <option value="2022">2022年</option>
                                    </select>
                                </div>
                            </div>
                            
                            <% if (serviceRecords != null && !serviceRecords.isEmpty()) { %>
                                <div class="timeline" id="service-timeline">
                                    <% for (ServiceRecord record : serviceRecords) { %>
                                        <div class="timeline-item" data-year="<%= new SimpleDateFormat("yyyy").format(record.getActivityDate()) %>">
                                            <div class="timeline-marker"></div>
                                            <div class="timeline-content">
                                                <div class="timeline-date">
                                                    <%= dateFormat.format(record.getActivityDate()) %>
                                                </div>
                                                <div class="timeline-title">
                                                    <%= record.getActivityTitle() %>
                                                </div>
                                                <div class="timeline-details">
                                                    <div class="timeline-detail">
                                                        <i class="fas fa-clock"></i>
                                                        <span><%= record.getHours() %> 小时</span>
                                                    </div>
                                                    <div class="timeline-detail">
                                                        <i class="fas fa-map-marker-alt"></i>
                                                        <span><%= record.getLocation() %></span>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    <% } %>
                                </div>
                            <% } else { %>
                                <div class="empty-state">
                                    <i class="fas fa-history"></i>
                                    <h3>暂无服务记录</h3>
                                    <p>参与志愿活动后，您的服务记录将显示在这里</p>
                                    <a href="<%= request.getContextPath() %>/activities" class="btn-primary" style="display: inline-block; margin-top: 15px; text-decoration: none;">
                                        去参与活动
                                    </a>
                                </div>
                            <% } %>
                        </div>
                        
                        <!-- 成就徽章标签页 -->
                        <div class="tab-pane" id="badges">
                            <div class="section-title">
                                <span>成就徽章</span>
                                <div>
                                    <span style="color: #6B7280; font-size: 14px;">
                                        已获得 <%= badges.stream().filter(Badge::isEarned).count() %>/<%= badges.size() %> 个徽章
                                    </span>
                                </div>
                            </div>
                            
                            <% if (badges != null && !badges.isEmpty()) { %>
                                <div class="badges-container">
                                    <% for (Badge badge : badges) { %>
                                        <div class="badge-card <%= badge.isEarned() ? "earned" : "locked" %>">
                                            <div class="badge-icon <%= badge.getRarity() %>">
                                                <i class="fas <%= badge.getIcon() != null ? badge.getIcon() : "fa-award" %>"></i>
                                            </div>
                                            <div class="badge-name"><%= badge.getName() %></div>
                                            <div class="badge-desc"><%= badge.getDescription() %></div>
                                            <div class="badge-status <%= badge.isEarned() ? "earned" : "locked" %>">
                                                <%= badge.isEarned() ? "已获得" : "未获得" %>
                                            </div>
                                        </div>
                                    <% } %>
                                </div>
                            <% } else { %>
                                <div class="empty-state">
                                    <i class="fas fa-award"></i>
                                    <h3>暂无成就徽章</h3>
                                    <p>通过参与活动和服务社区来解锁成就徽章</p>
                                </div>
                            <% } %>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        // 标签页切换
        document.addEventListener('DOMContentLoaded', function() {
            // 标签页点击事件
            document.querySelectorAll('.tab-item').forEach(tab => {
                tab.addEventListener('click', function() {
                    const tabId = this.getAttribute('data-tab');
                    
                    // 更新标签页激活状态
                    document.querySelectorAll('.tab-item').forEach(t => {
                        t.classList.remove('active');
                    });
                    this.classList.add('active');
                    
                    // 显示对应的内容面板
                    document.querySelectorAll('.tab-pane').forEach(pane => {
                        pane.classList.remove('active');
                    });
                    document.getElementById(tabId).classList.add('active');
                });
            });
            
            // 导航菜单点击事件
            document.querySelectorAll('.nav-item').forEach(item => {
                item.addEventListener('click', function() {
                    document.querySelectorAll('.nav-item').forEach(nav => {
                        nav.classList.remove('active');
                    });
                    this.classList.add('active');
                });
            });
        });
        
        // 编辑模式切换
        function toggleEditMode(section) {
            if (section === 'basic-info') {
                const form = document.getElementById('basic-info-form');
                const inputs = form.querySelectorAll('input:not([disabled])');
                const actions = document.getElementById('basic-info-actions');
                const editBtn = form.querySelector('.edit-btn');
                
                if (inputs[0].disabled) {
                    // 进入编辑模式
                    inputs.forEach(input => input.disabled = false);
                    actions.style.display = 'flex';
                    editBtn.innerHTML = '<i class="fas fa-times"></i> 取消编辑';
                    editBtn.onclick = function() { toggleEditMode('basic-info'); };
                } else {
                    // 退出编辑模式
                    inputs.forEach(input => input.disabled = true);
                    actions.style.display = 'none';
                    editBtn.innerHTML = '<i class="fas fa-edit"></i> 编辑信息';
                    editBtn.onclick = function() { toggleEditMode('basic-info'); };
                    // 重置表单
                    form.reset();
                }
            } else if (section === 'skills') {
                const display = document.getElementById('skills-display');
                const edit = document.getElementById('skills-edit');
                const editBtn = document.querySelector('#skills .edit-btn');
                
                if (display.style.display !== 'none') {
                    // 进入编辑模式
                    display.style.display = 'none';
                    edit.style.display = 'block';
                    editBtn.innerHTML = '<i class="fas fa-times"></i> 取消编辑';
                    editBtn.onclick = function() { toggleEditMode('skills'); };
                } else {
                    // 退出编辑模式
                    display.style.display = 'block';
                    edit.style.display = 'none';
                    editBtn.innerHTML = '<i class="fas fa-edit"></i> 编辑技能';
                    editBtn.onclick = function() { toggleEditMode('skills'); };
                }
            }
        }
        
        // 技能管理
        let selectedSkills = [];
        
        function addSkill() {
            const select = document.getElementById('skill-select');
            const customInput = document.getElementById('custom-skill');
            let skill = '';
            
            if (select.value) {
                skill = select.value;
            } else if (customInput.value.trim()) {
                skill = customInput.value.trim();
            }
            
            if (skill && !selectedSkills.includes(skill)) {
                selectedSkills.push(skill);
                updateSkillsForm();
                
                // 清空输入
                select.value = '';
                customInput.value = '';
            }
        }
        
        function selectSkill(skill) {
            if (!selectedSkills.includes(skill)) {
                selectedSkills.push(skill);
                updateSkillsForm();
            }
        }
        
        function removeSkill(skill) {
            selectedSkills = selectedSkills.filter(s => s !== skill);
            updateSkillsForm();
        }
        
        function updateSkillsForm() {
            const form = document.getElementById('skills-form');
            // 移除现有的技能输入
            const existingInputs = form.querySelectorAll('input[name="skills"]');
            existingInputs.forEach(input => input.remove());
            
            // 添加新的技能输入
            selectedSkills.forEach(skill => {
                const input = document.createElement('input');
                input.type = 'hidden';
                input.name = 'skills';
                input.value = skill;
                form.appendChild(input);
            });
            
            // 更新显示
            const display = document.getElementById('skills-display');
            display.innerHTML = '';
            
            if (selectedSkills.length === 0) {
                display.innerHTML = `
                    <div class="empty-state">
                        <i class="fas fa-tools"></i>
                        <p>暂无技能信息</p>
                    </div>
                `;
            } else {
                selectedSkills.forEach(skill => {
                    const tag = document.createElement('div');
                    tag.className = 'skill-tag';
                    tag.innerHTML = `
                        <span>${skill}</span>
                        <span class="remove" onclick="removeSkill('${skill}')">
                            <i class="fas fa-times"></i>
                        </span>
                    `;
                    display.appendChild(tag);
                });
            }
        }
        
        // 初始化技能
        <% for (String skill : skills) { %>
            selectedSkills.push('<%= skill %>');
        <% } %>
        updateSkillsForm();
        
        // 时间线筛选
        function filterTimeline() {
            const year = document.getElementById('year-filter').value;
            const items = document.querySelectorAll('.timeline-item');
            
            items.forEach(item => {
                if (year === 'all' || item.getAttribute('data-year') === year) {
                    item.style.display = 'block';
                } else {
                    item.style.display = 'none';
                }
            });
        }
    </script>
</body>
</html>