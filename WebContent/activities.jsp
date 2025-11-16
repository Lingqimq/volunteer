<%@page import="com.volunteer.util.ActivityUtil"%>
<%@page import="java.util.HashMap"%>
<%@page import="com.volunteer.dao.ActivityDAO"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.volunteer.model.Activity" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.volunteer.model.Volunteer" %>
<%@ page import="java.util.Map" %>
<%@ include file="navbar.jsp" %>

<%  
    // 获取活动列表和筛选参数
    List<Activity> activities = (List<Activity>) request.getAttribute("activities");
    String keyword = (String) request.getAttribute("keyword");
    String dateFilter = (String) request.getAttribute("dateFilter");
    String typeFilter = (String) request.getAttribute("typeFilter");
    String locationFilter = (String) request.getAttribute("locationFilter");
    
    // 设置默认值
    if (keyword == null) keyword = "";
    if (dateFilter == null) dateFilter = "all";
    if (typeFilter == null) typeFilter = "all";
    if (locationFilter == null) locationFilter = "all";
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");
    
    // 获取成功/错误消息
    String successMessage = (String) session.getAttribute("successMessage");
    String errorMessage = (String) session.getAttribute("errorMessage");
    
    // 清除消息，避免重复显示
    session.removeAttribute("successMessage");
    session.removeAttribute("errorMessage");
%>
<html>
<head>
    <title>活动中心 - 志愿者管理系统</title>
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
        
        /* 搜索筛选区域 */
        .search-filters {
            background: white;
            border-radius: 10px;
            padding: 25px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            margin-bottom: 30px;
        }
        
        .search-box {
            position: relative;
            margin-bottom: 20px;
        }
        
        .search-box i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #6B7280;
        }
        
        .search-box input {
            width: 100%;
            padding: 12px 15px 12px 45px;
            border: 2px solid #E5E7EB;
            border-radius: 8px;
            font-size: 16px;
            transition: border-color 0.3s;
        }
        
        .search-box input:focus {
            outline: none;
            border-color: #3B82F6;
        }
        
        .filter-tabs {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
        }
        
        .filter-group {
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .filter-label {
            font-weight: 500;
            color: #374151;
            white-space: nowrap;
        }
        
        .filter-btn {
            padding: 8px 16px;
            background: #F3F4F6;
            border: none;
            border-radius: 20px;
            cursor: pointer;
            transition: all 0.3s;
            font-size: 14px;
            color: #6B7280;
        }
        
        .filter-btn.active {
            background: #3B82F6;
            color: white;
        }
        
        .filter-btn:hover {
            background: #E5E7EB;
        }
        
        .filter-btn.active:hover {
            background: #2563EB;
        }
        
        /* 活动网格样式 */
        .activities-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
            gap: 25px;
        }
        
        .activity-card {
            background: white;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            transition: transform 0.3s, box-shadow 0.3s;
            display: flex;
            flex-direction: column;
        }
        
        .activity-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 15px rgba(0, 0, 0, 0.1);
        }
        
        .card-image {
            height: 160px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            position: relative;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 48px;
        }
        
        .status-badge {
            position: absolute;
            top: 12px;
            right: 12px;
            padding: 5px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 500;
        }
        
        .status-available {
            background: #10B981;
            color: white;
        }
        
        .status-upcoming {
            background: #3B82F6;
            color: white;
        }
        
        .status-limited {
            background: #F59E0B;
            color: white;
        }
        
        .status-full {
            background: #6B7280;
            color: white;
        }
        
        .card-content {
            padding: 20px;
            flex: 1;
        }
        
        .activity-title {
            font-size: 18px;
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 8px;
            line-height: 1.3;
        }
        
        .activity-desc {
            color: #6B7280;
            font-size: 14px;
            margin-bottom: 15px;
            line-height: 1.5;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        
        .activity-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            margin-bottom: 15px;
        }
        
        .activity-tag {
            padding: 4px 10px;
            background: #F3F4F6;
            border-radius: 12px;
            font-size: 12px;
            color: #4B5563;
        }
        
        .activity-meta {
            display: flex;
            flex-direction: column;
            gap: 10px;
        }
        
        .meta-item {
            display: flex;
            align-items: center;
            gap: 10px;
            color: #6B7280;
            font-size: 14px;
        }
        
        .meta-item i {
            width: 16px;
            text-align: center;
            color: #9CA3AF;
        }
        
        .progress-container {
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .progress-bar {
            flex: 1;
            height: 6px;
            background: #E5E7EB;
            border-radius: 3px;
            overflow: hidden;
        }
        
        .progress {
            height: 100%;
            border-radius: 3px;
            transition: width 0.3s;
        }
        
        .progress-high {
            background: #10B981;
        }
        
        .progress-medium {
            background: #F59E0B;
        }
        
        .progress-low {
            background: #EF4444;
        }
               
        .btn-primary {
            flex: 2;
            padding: 10px 16px;
            background: #F59E0B;
            color: white;
            border: none;
            border-radius: 6px;
            font-weight: 500;
            cursor: pointer;
            transition: background 0.3s;
        }
        
        .btn-primary:hover {
            background: #D97706;
        }
        
        .btn-primary:disabled {
            background: #9CA3AF;
            cursor: not-allowed;
        }
        
		/* 查看详情链接样式 - 保持与按钮一致的外观 */
		.btn-secondary-link {
		    flex: 1;
		    padding: 10px 16px;
		    background: white;
		    color: #3B82F6;
		    border: 1px solid #3B82F6;
		    border-radius: 6px;
		    font-weight: 500;
		    cursor: pointer;
		    transition: all 0.3s;
		    text-decoration: none;
		    text-align: center;
		    display: inline-block;
		    font-family: inherit;
		    font-size: 14px;
		    line-height: 1.5;
		}
		
		.btn-secondary-link:hover {
		    background: #3B82F6;
		    color: white;
		    text-decoration: none;
		}
		
		/* 确保按钮和链接在flex布局中对齐 */
		.card-actions {
		    padding: 0 20px 20px;
		    display: flex;
		    gap: 10px;
		    align-items: stretch;
		}
		
		.card-actions form {
		    display: contents;
		}
		
		.card-actions .btn-primary,
		.card-actions .btn-registered,
		.card-actions .btn-secondary-link {
		    margin: 0;
		    height: auto;
		    min-height: 38px;
		    display: flex;
		    align-items: center;
		    justify-content: center;
		}
        
        .btn-registered {
            flex: 1;
            padding: 10px 16px;
            background: #3B82F6;
            color: white;
            border: none;
            border-radius: 6px;
            font-weight: 500;
            cursor: default;
        }
        
        /* 空状态样式 */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            background: white;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
        }
        
        .empty-state i {
            font-size: 64px;
            color: #D1D5DB;
            margin-bottom: 20px;
        }
        
        .empty-state h3 {
            color: #6B7280;
            margin-bottom: 10px;
        }
        
        .empty-state p {
            color: #9CA3AF;
            margin-bottom: 20px;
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
        
        /* 响应式设计 */
        @media (max-width: 1024px) {
            .activities-grid {
                grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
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
            
            .filter-tabs {
                flex-direction: column;
                align-items: flex-start;
            }
            
            .filter-group {
                flex-wrap: wrap;
            }
        }
        
        @media (max-width: 480px) {
            .activities-grid {
                grid-template-columns: 1fr;
            }
            
            .main-content {
                padding: 15px;
            }
        }
    </style>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <div class="container">
        <!-- 侧边栏 -->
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
                    <h1>发现志愿活动</h1>
                    <p>找到适合您的志愿服务机会，为社会贡献力量</p>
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
            
            <!-- 搜索筛选区域 -->
            <div class="search-filters">
                <form method="get" action="<%= request.getContextPath() %>/activities" id="searchForm">
                    <div class="search-box">
                        <i class="fas fa-search"></i>
                        <input type="text" name="keyword" value="<%= keyword %>" placeholder="搜索活动名称、地点或关键词...">
                    </div>
                    
                    <div class="filter-tabs">
                        <div class="filter-group">
                            <span class="filter-label">日期:</span>
                            <button type="button" class="filter-btn <%= "all".equals(dateFilter) ? "active" : "" %>" data-filter="date" data-value="all">全部</button>
                            <button type="button" class="filter-btn <%= "thisWeek".equals(dateFilter) ? "active" : "" %>" data-filter="date" data-value="thisWeek">本周</button>
                            <button type="button" class="filter-btn <%= "thisMonth".equals(dateFilter) ? "active" : "" %>" data-filter="date" data-value="thisMonth">本月</button>
                            <button type="button" class="filter-btn <%= "upcoming".equals(dateFilter) ? "active" : "" %>" data-filter="date" data-value="upcoming">即将开始</button>
                            <input type="hidden" name="dateFilter" id="dateFilter" value="<%= dateFilter %>">
                        </div>
                        
                        <div class="filter-group">
                            <span class="filter-label">类型:</span>
                            <button type="button" class="filter-btn <%= "all".equals(typeFilter) ? "active" : "" %>" data-filter="type" data-value="all">全部</button>
                            <button type="button" class="filter-btn <%= "environmental".equals(typeFilter) ? "active" : "" %>" data-filter="type" data-value="environmental">环保</button>
                            <button type="button" class="filter-btn <%= "education".equals(typeFilter) ? "active" : "" %>" data-filter="type" data-value="education">教育</button>
                            <button type="button" class="filter-btn <%= "elderly".equals(typeFilter) ? "active" : "" %>" data-filter="type" data-value="elderly">助老</button>
                            <button type="button" class="filter-btn <%= "medical".equals(typeFilter) ? "active" : "" %>" data-filter="type" data-value="medical">医疗</button>
                            <button type="button" class="filter-btn <%= "animal".equals(typeFilter) ? "active" : "" %>" data-filter="type" data-value="animal">动物保护</button>
                            <input type="hidden" name="typeFilter" id="typeFilter" value="<%= typeFilter %>">
                        </div>
                        
                        <div class="filter-group">
                            <span class="filter-label">地点:</span>
                            <button type="button" class="filter-btn <%= "all".equals(locationFilter) ? "active" : "" %>" data-filter="location" data-value="all">全部</button>
                            <button type="button" class="filter-btn <%= "社区".equals(locationFilter) ? "active" : "" %>" data-filter="location" data-value="社区">社区</button>
                            <button type="button" class="filter-btn <%= "图书馆".equals(locationFilter) ? "active" : "" %>" data-filter="location" data-value="图书馆">图书馆</button>
                            <button type="button" class="filter-btn <%= "公园".equals(locationFilter) ? "active" : "" %>" data-filter="location" data-value="公园">公园</button>
                            <button type="button" class="filter-btn <%= "市中心".equals(locationFilter) ? "active" : "" %>" data-filter="location" data-value="市中心">市中心</button>
                            <input type="hidden" name="locationFilter" id="locationFilter" value="<%= locationFilter %>">
                        </div>
                    </div>
                </form>
            </div>
            
            <!-- 活动列表 -->
            <% if (activities != null && !activities.isEmpty()) { %>
                <div class="activities-grid">
                	<%
    					// 获取预加载的报名状态
    					Map<Integer, Boolean> registrationStatus = (Map<Integer, Boolean>) request.getAttribute("registrationStatus");
    					if (registrationStatus == null) {
        					registrationStatus = new HashMap<>();
    					}
					%>
               
                    <% for (Activity activity : activities) {
                    	// 从预加载的Map中获取报名状态
                        boolean isRegistered = registrationStatus.getOrDefault(activity.getId(), false);
                    	
                        // 计算报名进度百分比
                        double progressPercent = 0;
                        if (activity.getRequiredVolunteers() > 0) {
                            progressPercent = (double) activity.getCurrentVolunteers() / activity.getRequiredVolunteers() * 100;
                        }
                        
                        // 确定进度条颜色
                        String progressClass = "progress-high";
                        if (progressPercent >= 80) {
                            progressClass = "progress-low";
                        } else if (progressPercent >= 60) {
                            progressClass = "progress-medium";
                        }
                        
                        // 确定状态徽章
                        String statusClass = "status-available";
                        String statusText = "可报名";
                        
                        if (progressPercent >= 100) {
                            statusClass = "status-full";
                            statusText = "已报满";
                        } else if (progressPercent >= 80) {
                            statusClass = "status-limited";
                            statusText = "名额紧张";
                        }
                        
                        // 获取活动类型显示名称
                        String typeDisplayName = ActivityUtil.getTypeDisplayName(activity.getType());
                        
                         // 检查用户是否已报名此活动
                       // boolean isRegistered = ActivityDAO.isVolunteerRegistered(volunteer.getId(), activity.getId());
                    %>
                        <div class="activity-card">
                            <div class="card-image">
                                <i class="fas <%= ActivityUtil.getActivityIcon(activity.getType()) %>"></i>
                                <span class="status-badge <%= statusClass %>"><%= statusText %></span>
                            </div>
                            
                            <div class="card-content">
                                <h3 class="activity-title"><%= activity.getTitle() %></h3>
                                <p class="activity-desc"><%= activity.getDescription() %></p>
                                
                                <div class="activity-tags">
                                    <span class="activity-tag"><%= typeDisplayName %></span>
                                </div>
                                
                                <div class="activity-meta">
                                    <div class="meta-item">
                                        <i class="fas fa-calendar"></i>
                                        <span><%= dateFormat.format(activity.getStartTime()) %></span>
                                    </div>
                                    <div class="meta-item">
                                        <i class="fas fa-map-marker-alt"></i>
                                        <span><%= activity.getLocation() %></span>
                                    </div>
                                    <div class="meta-item">
                                        <i class="fas fa-users"></i>
                                        <div class="progress-container">
                                            <span><%= activity.getCurrentVolunteers() %>/<%= activity.getRequiredVolunteers() %> 人</span>
                                            <div class="progress-bar">
                                                <div class="progress <%= progressClass %>" style="width: <%= progressPercent %>%"></div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            
                            <div class="card-actions">
                                <% if (isRegistered) { %>
                                    <button class="btn-registered" disabled>
                                        <i class="fas fa-check"></i> 已报名
                                    </button>
                                <% } else if (progressPercent >= 100) { %>
                                    <button class="btn-primary" disabled>已报满</button>
                                <% } else { %>
                                    <form method="post" action="<%= request.getContextPath() %>/register-activity" style="display: contents;">
                                        <input type="hidden" name="activityId" value="<%= activity.getId() %>">
                                        <button type="submit" class="btn-primary">立即报名</button>
                                    </form>
                                <% } %>
							    <button onclick="navigateTo('<%= request.getContextPath() %>/activity-detail?id=<%= activity.getId() %>')"
							    class="btn-secondary-link">
							         查看详情
							    </button>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } else { %>
                <div class="empty-state">
                    <i class="fas fa-search"></i>
                    <h3>未找到相关活动</h3>
                    <p>尝试调整搜索条件或筛选条件，或稍后再来查看</p>
                    <a href="<%= request.getContextPath() %>/activities" class="btn-secondary-link" style="display: inline-block; text-decoration: none;">查看所有活动</a>
                </div>
            <% } %>
        </div>
    </div>

    <script>
        // 筛选按钮交互
        document.addEventListener('DOMContentLoaded', function() {
            // 筛选按钮点击事件
            document.querySelectorAll('.filter-btn').forEach(button => {
                button.addEventListener('click', function() {
                    const filterType = this.getAttribute('data-filter');
                    const filterValue = this.getAttribute('data-value');
                    
                    // 更新对应的隐藏输入框
                    document.getElementById(filterType + 'Filter').value = filterValue;
                    
                    // 更新按钮激活状态
                    const filterGroup = this.closest('.filter-group');
                    filterGroup.querySelectorAll('.filter-btn').forEach(btn => {
                        btn.classList.remove('active');
                    });
                    this.classList.add('active');
                    
                    // 提交表单
                    document.getElementById('searchForm').submit();
                });
            });
            
            // 搜索框输入防抖
            let searchTimeout;
            const searchInput = document.querySelector('input[name="keyword"]');
            searchInput.addEventListener('input', function() {
                clearTimeout(searchTimeout);
                searchTimeout = setTimeout(() => {
                    document.getElementById('searchForm').submit();
                }, 500);
            });
            
            // 导航菜单点击事件
            document.querySelectorAll('.nav-item').forEach(item => {
                item.addEventListener('click', function() {
                    // 移除所有active类
                    document.querySelectorAll('.nav-item').forEach(nav => {
                        nav.classList.remove('active');
                    });
                    // 为当前项添加active类
                    this.classList.add('active');
                    
                    // 实际项目中这里应该有页面跳转逻辑
                    // 这里只是演示，实际应根据菜单项跳转到对应页面
                });
            });
        });
    </script>
</body>
</html>