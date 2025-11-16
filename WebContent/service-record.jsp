<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.volunteer.model.ServiceRecord" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.volunteer.util.ActivityUtil" %>
<%@ include file="navbar.jsp" %>
<%
  
    List<ServiceRecord> serviceRecords = (List<ServiceRecord>) request.getAttribute("serviceRecords");
    Double totalServiceHours = (Double) request.getAttribute("totalServiceHours");
    Double monthlyServiceHours = (Double) request.getAttribute("monthlyServiceHours");
    Integer activityCount = (Integer) request.getAttribute("activityCount");
    List<Object[]> yearlyStats = (List<Object[]>) request.getAttribute("yearlyStats");
    List<Object[]> typeDistribution = (List<Object[]>) request.getAttribute("typeDistribution");
    
    String yearFilter = (String) request.getAttribute("yearFilter");
    String monthFilter = (String) request.getAttribute("monthFilter");
    String typeFilter = (String) request.getAttribute("typeFilter");
    
    // 设置默认值
    if (totalServiceHours == null) totalServiceHours = 0.0;
    if (monthlyServiceHours == null) monthlyServiceHours = 0.0;
    if (activityCount == null) activityCount = 0;
    if (yearFilter == null) yearFilter = "";
    if (monthFilter == null) monthFilter = "";
    if (typeFilter == null) typeFilter = "all";
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    SimpleDateFormat datetimeFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");
    
    // 获取当前年份和月份用于筛选器
    java.util.Calendar cal = java.util.Calendar.getInstance();
    int currentYear = cal.get(java.util.Calendar.YEAR);
    int currentMonth = cal.get(java.util.Calendar.MONTH) + 1;
%>
<html>
<head>
    <title>服务记录 - 志愿者管理系统</title>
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
        
        /* 筛选器样式 */
        .filters-container {
            background: white;
            border-radius: 10px;
            padding: 20px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            margin-bottom: 30px;
        }
        
        .filter-group {
            display: flex;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
        }
        
        .filter-label {
            font-weight: 500;
            color: #374151;
            white-space: nowrap;
        }
        
        .filter-select {
            padding: 8px 12px;
            border: 1px solid #D1D5DB;
            border-radius: 6px;
            background: white;
            font-size: 14px;
            min-width: 120px;
        }
        
        .filter-btn {
            background: #3B82F6;
            color: white;
            border: none;
            padding: 8px 16px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            transition: background 0.3s;
        }
        
        .filter-btn:hover {
            background: #2563EB;
        }
        
        .reset-btn {
            background: #6B7280;
            color: white;
            border: none;
            padding: 8px 16px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            transition: background 0.3s;
        }
        
        .reset-btn:hover {
            background: #4B5563;
        }
        
        /* 统计头部 */
        .stats-header {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .stat-card-large {
            background: white;
            border-radius: 10px;
            padding: 25px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            text-align: center;
            transition: transform 0.3s, box-shadow 0.3s;
        }
        
        .stat-card-large:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 12px rgba(0, 0, 0, 0.1);
        }
        
        .stat-value-large {
            font-size: 32px;
            font-weight: 700;
            margin-bottom: 5px;
        }
        
        .stat-card-large.hours {
            border-left: 4px solid #3B82F6;
        }
        
        .stat-card-large.hours .stat-value-large {
            color: #3B82F6;
        }
        
        .stat-card-large.monthly {
            border-left: 4px solid #10B981;
        }
        
        .stat-card-large.monthly .stat-value-large {
            color: #10B981;
        }
        
        .stat-card-large.activities {
            border-left: 4px solid #F59E0B;
        }
        
        .stat-card-large.activities .stat-value-large {
            color: #F59E0B;
        }
        
        /* 数据可视化区域 */
        .visualization-section {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 30px;
        }
        
        .chart-container {
            background: white;
            border-radius: 10px;
            padding: 25px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
        }
        
        .chart-title {
            font-size: 18px;
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        
        .chart-placeholder {
            height: 200px;
            background: #F8F9FA;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #6B7280;
            font-size: 14px;
        }
        
        /* 服务记录列表 */
        .records-section {
            background: white;
            border-radius: 10px;
            padding: 25px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
        }
        
        .section-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        
        .section-title {
            font-size: 20px;
            font-weight: 600;
            color: #1F2937;
        }
        
        .export-btn {
            background: #10B981;
            color: white;
            border: none;
            padding: 8px 16px;
            border-radius: 6px;
            cursor: pointer;
            font-size: 14px;
            transition: background 0.3s;
            display: flex;
            align-items: center;
            gap: 5px;
        }
        
        .export-btn:hover {
            background: #047857;
        }
        
        .records-table {
            width: 100%;
            border-collapse: collapse;
        }
        
        .records-table th {
            text-align: left;
            padding: 12px 15px;
            border-bottom: 1px solid #E5E7EB;
            color: #6B7280;
            font-weight: 500;
            font-size: 14px;
        }
        
        .records-table td {
            padding: 15px;
            border-bottom: 1px solid #F3F4F6;
        }
        
        .activity-title {
            font-weight: 500;
            color: #1F2937;
        }
        
        .activity-type {
            display: inline-block;
            background: #F3F4F6;
            color: #4B5563;
            padding: 4px 8px;
            border-radius: 12px;
            font-size: 12px;
            margin-top: 5px;
        }
        
        .hours-badge {
            background: #EFF6FF;
            color: #1E40AF;
            padding: 6px 12px;
            border-radius: 16px;
            font-weight: 500;
            font-size: 14px;
        }
        
        .no-records {
            text-align: center;
            padding: 40px;
            color: #6B7280;
        }
        
        /* 年度统计表格 */
        .yearly-stats {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }
        
        .yearly-stats th,
        .yearly-stats td {
            padding: 10px 15px;
            text-align: left;
            border-bottom: 1px solid #E5E7EB;
        }
        
        .yearly-stats th {
            background: #F8F9FA;
            font-weight: 500;
            color: #374151;
        }
        
        /* 类型分布列表 */
        .type-list {
            list-style: none;
            margin-top: 15px;
        }
        
        .type-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 12px 0;
            border-bottom: 1px solid #F3F4F6;
        }
        
        .type-name {
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .type-icon {
            width: 24px;
            height: 24px;
            border-radius: 6px;
            background: #EFF6FF;
            color: #3B82F6;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
        }
        
        .type-stats {
            display: flex;
            gap: 15px;
            color: #6B7280;
            font-size: 14px;
        }
        
        /* 响应式设计 */
        @media (max-width: 1024px) {
            .visualization-section {
                grid-template-columns: 1fr;
            }
            
            .stats-header {
                grid-template-columns: repeat(2, 1fr);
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
            
            .stats-header {
                grid-template-columns: 1fr;
            }
            
            .filter-group {
                flex-direction: column;
                align-items: stretch;
            }
            
            .filter-select {
                width: 100%;
            }
            
            .records-table {
                display: block;
                overflow-x: auto;
            }
        }
        
        @media (max-width: 480px) {
            .main-content {
                padding: 15px;
            }
            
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
                    <h1>服务记录</h1>
                    <p>查看您的志愿服务历史和统计信息</p>
                </div>
            </div>
            
            <!-- 筛选器 -->
            <div class="filters-container">
                <form method="get" action="<%= request.getContextPath() %>/service-record" id="filterForm">
                    <div class="filter-group">
                        <span class="filter-label">筛选条件:</span>
                        
                        <select name="year" class="filter-select" onchange="this.form.submit()">
                            <option value="">所有年份</option>
                            <% for (int year = currentYear; year >= currentYear - 5; year--) { %>
                                <option value="<%= year %>" <%= yearFilter.equals(String.valueOf(year)) ? "selected" : "" %>>
                                    <%= year %>年
                                </option>
                            <% } %>
                        </select>
                        
                        <select name="month" class="filter-select" onchange="this.form.submit()">
                            <option value="">所有月份</option>
                            <% for (int month = 1; month <= 12; month++) { %>
                                <option value="<%= month %>" <%= monthFilter.equals(String.valueOf(month)) ? "selected" : "" %>>
                                    <%= month %>月
                                </option>
                            <% } %>
                        </select>
                        
                        <select name="type" class="filter-select" onchange="this.form.submit()">
                            <option value="all">所有类型</option>
                            <option value="environmental" <%= "environmental".equals(typeFilter) ? "selected" : "" %>>环保</option>
                            <option value="education" <%= "education".equals(typeFilter) ? "selected" : "" %>>教育</option>
                            <option value="elderly" <%= "elderly".equals(typeFilter) ? "selected" : "" %>>助老</option>
                            <option value="medical" <%= "medical".equals(typeFilter) ? "selected" : "" %>>医疗</option>
                            <option value="animal" <%= "animal".equals(typeFilter) ? "selected" : "" %>>动物保护</option>
                            <option value="community" <%= "community".equals(typeFilter) ? "selected" : "" %>>社区服务</option>
                        </select>
                        
                        <button type="button" class="reset-btn" onclick="resetFilters()">
                            <i class="fas fa-refresh"></i> 重置
                        </button>
                    </div>
                </form>
            </div>
            
            <!-- 统计头部 -->
            <div class="stats-header">
                <div class="stat-card-large hours">
                    <div class="stat-value-large"><%= String.format("%.1f", totalServiceHours) %>h</div>
                    <div class="stat-label">总服务时长</div>
                </div>
                <div class="stat-card-large monthly">
                    <div class="stat-value-large"><%= String.format("%.1f", monthlyServiceHours) %>h</div>
                    <div class="stat-label">本月服务时长</div>
                </div>
                <div class="stat-card-large activities">
                    <div class="stat-value-large"><%= activityCount %></div>
                    <div class="stat-label">参与活动数</div>
                </div>
            </div>
            
            <!-- 数据可视化 -->
            <div class="visualization-section">
                <div class="chart-container">
                    <div class="chart-title">
                        <span>年度服务统计</span>
                    </div>
                    
                    <% if (yearlyStats != null && !yearlyStats.isEmpty()) { %>
                        <table class="yearly-stats">
                            <thead>
                                <tr>
                                    <th>年份</th>
                                    <th>服务时长</th>
                                    <th>活动数量</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (Object[] stat : yearlyStats) { %>
                                    <tr>
                                        <td><%= stat[0] %>年</td>
                                        <td><%= String.format("%.1f", stat[1]) %> 小时</td>
                                        <td><%= stat[2] %> 个</td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>
                    <% } else { %>
                        <div class="chart-placeholder">
                            <i class="fas fa-chart-bar" style="font-size: 48px; margin-bottom: 10px;"></i>
                            <p>暂无年度统计数据</p>
                        </div>
                    <% } %>
                </div>
                
                <div class="chart-container">
                    <div class="chart-title">
                        <span>服务类型分布</span>
                    </div>
                    
                    <% if (typeDistribution != null && !typeDistribution.isEmpty()) { %>
                        <ul class="type-list">
                            <% for (Object[] distribution : typeDistribution) { 
                                String typeName = ActivityUtil.getTypeDisplayName((String) distribution[0]);
                                String typeIcon = ActivityUtil.getActivityIcon((String) distribution[0]);
                                double hours = (Double) distribution[1];
                                int count = (Integer) distribution[2];
                            %>
                                <li class="type-item">
                                    <div class="type-name">
                                        <div class="type-icon">
                                            <i class="fas <%= typeIcon %>"></i>
                                        </div>
                                        <span><%= typeName %></span>
                                    </div>
                                    <div class="type-stats">
                                        <span><%= String.format("%.1f", hours) %>h</span>
                                        <span><%= count %>次</span>
                                    </div>
                                </li>
                            <% } %>
                        </ul>
                    <% } else { %>
                        <div class="chart-placeholder">
                            <i class="fas fa-chart-pie" style="font-size: 48px; margin-bottom: 10px;"></i>
                            <p>暂无类型分布数据</p>
                        </div>
                    <% } %>
                </div>
            </div>
            
            <!-- 服务记录列表 -->
            <div class="records-section">
                <div class="section-header">
                    <h2 class="section-title">服务历史</h2>
                    <div>
                        <button class="export-btn" onclick="exportServiceRecord()">
                            <i class="fas fa-download"></i> 导出记录
                        </button>
                    </div>
                </div>
                
                <% if (serviceRecords != null && !serviceRecords.isEmpty()) { %>
                    <table class="records-table">
                        <thead>
                            <tr>
                                <th>活动名称</th>
                                <th>服务日期</th>
                                <th>服务时长</th>
                                <th>地点</th>
                                <th>记录时间</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (ServiceRecord record : serviceRecords) { 
                                String typeName = ActivityUtil.getTypeDisplayName(record.getType());
                                String typeIcon = ActivityUtil.getActivityIcon(record.getType());
                            %>
                                <tr>
                                    <td>
                                        <div class="activity-title"><%= record.getActivityTitle() %></div>
                                        <div class="activity-type">
                                            <i class="fas <%= typeIcon %>" style="margin-right: 5px;"></i>
                                            <%= typeName %>
                                        </div>
                                    </td>
                                    <td><%= dateFormat.format(record.getActivityDate()) %></td>
                                    <td>
                                        <span class="hours-badge"><%= record.getHours() %> 小时</span>
                                    </td>
                                    <td><%= record.getLocation() %></td>
                                    <td>
                                        <%= record.getRecordTime() != null ? 
                                            datetimeFormat.format(record.getRecordTime()) : "" %>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="no-records">
                        <i class="fas fa-history fa-3x" style="color: #D1D5DB; margin-bottom: 15px;"></i>
                        <h3>暂无服务记录</h3>
                        <p>当前筛选条件下没有找到服务记录</p>
                        <a href="<%= request.getContextPath() %>/activities" style="color: #3B82F6; text-decoration: none; margin-top: 10px; display: inline-block;">
                            去参与活动 &rarr;
                        </a>
                    </div>
                <% } %>
            </div>
        </div>
    </div>

    <script>
        // 重置筛选器
        function resetFilters() {
            document.querySelectorAll('.filter-select').forEach(select => {
                select.value = '';
            });
            document.getElementById('filterForm').submit();
        }
        
        // 导出服务记录
        function exportServiceRecord() {
            // 获取当前筛选参数
            const year = document.querySelector('select[name="year"]').value;
            const month = document.querySelector('select[name="month"]').value;
            const type = document.querySelector('select[name="type"]').value;
            
            // 构建导出URL
            let exportUrl = '<%= request.getContextPath() %>/export-service-record?';
            const params = [];
            
            if (year) params.push('year=' + year);
            if (month) params.push('month=' + month);
            if (type && type !== 'all') params.push('type=' + type);
            
            exportUrl += params.join('&');
            
            // 在实际项目中，这里会打开导出窗口或下载文件
            // 现在我们先显示一个提示
            alert('导出功能开发中...\n导出参数: ' + (params.length > 0 ? params.join(', ') : '全部数据'));
            
            // 实际实现应该是:
            // window.location.href = exportUrl;
        }
        
        // 设置当前导航项激活状态
        document.addEventListener('DOMContentLoaded', function() {
            const currentPage = window.location.pathname;
            document.querySelectorAll('.nav-item a').forEach(link => {
                if (link.getAttribute('href') === currentPage) {
                    link.parentElement.classList.add('active');
                }
            });
        });
    </script>
</body>
</html>