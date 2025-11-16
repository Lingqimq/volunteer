<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.volunteer.model.Activity" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.volunteer.model.Volunteer" %>
<%@ include file="navbar.jsp" %>

<% 
    // 获取仪表盘数据
    Double monthlyHours = (Double) request.getAttribute("monthlyHours");
    Integer activityCount = (Integer) request.getAttribute("activityCount");
    Integer upcomingCount = (Integer) request.getAttribute("upcomingCount");
    List<Activity> registeredActivities = (List<Activity>) request.getAttribute("registeredActivities");
    
    // 设置默认值
    if (monthlyHours == null) monthlyHours = 0.0;
    if (activityCount == null) activityCount = 0;
    if (upcomingCount == null) upcomingCount = 0;
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");
%>
<!DOCTYPE html>
<html>
<head>
    <title>志愿者仪表盘 - 志愿者管理系统</title>
    <style>
    * {
        margin: 0;
        padding: 0;
        box-sizing: border-box;
    }
    
    html, body {
        height: 100%;
        overflow: hidden; /* 防止整个页面滚动 */
    }
    
    body {
        font-family: 'Inter', 'Arial', sans-serif;
        background-color: #f8f9fa;
        color: #333;
        line-height: 1.6;
    }
    
    .container {
        display: flex;
        height: 100vh; /* 使用视口高度 */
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
    
    .welcome h1 {
        color: #1F2937;
        font-size: 28px;
        font-weight: 600;
    }
    
    .welcome p {
        color: #6B7280;
        margin-top: 5px;
    }
    
    .date-display {
        color: #6B7280;
        font-size: 14px;
    }
    
    /* 统计卡片样式 */
    .stats-cards {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 20px;
        margin-bottom: 30px;
    }
    
    .stat-card {
        background: white;
        border-radius: 10px;
        padding: 25px;
        box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
        transition: transform 0.3s, box-shadow 0.3s;
        cursor: pointer;
    }
    
    .stat-card:hover {
        transform: translateY(-5px);
        box-shadow: 0 10px 15px rgba(0, 0, 0, 0.1);
    }
    
    .stat-card.hours {
        border-left: 4px solid #3B82F6;
    }
    
    .stat-card.activities {
        border-left: 4px solid #10B981;
    }
    
    .stat-card.upcoming {
        border-left: 4px solid #F59E0B;
    }
    
    .stat-icon {
        width: 50px;
        height: 50px;
        border-radius: 10px;
        display: flex;
        align-items: center;
        justify-content: center;
        margin-bottom: 15px;
    }
    
    .stat-card.hours .stat-icon {
        background: #DBEAFE;
        color: #3B82F6;
    }
    
    .stat-card.activities .stat-icon {
        background: #D1FAE5;
        color: #10B981;
    }
    
    .stat-card.upcoming .stat-icon {
        background: #FEF3C7;
        color: #F59E0B;
    }
    
    .stat-value {
        font-size: 28px;
        font-weight: 700;
        margin-bottom: 5px;
    }
    
    .stat-card.hours .stat-value {
        color: #3B82F6;
    }
    
    .stat-card.activities .stat-value {
        color: #10B981;
    }
    
    .stat-card.upcoming .stat-value {
        color: #F59E0B;
    }
    
    .stat-label {
        color: #6B7280;
        font-size: 14px;
    }
    
    /* 活动列表样式 */
    .activities-section {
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
    
    .view-all {
        color: #3B82F6;
        text-decoration: none;
        font-size: 14px;
        font-weight: 500;
    }
    
    .view-all:hover {
        text-decoration: underline;
    }
    
    .activities-table {
        width: 100%;
        border-collapse: collapse;
    }
    
    .activities-table th {
        text-align: left;
        padding: 12px 15px;
        border-bottom: 1px solid #E5E7EB;
        color: #6B7280;
        font-weight: 500;
        font-size: 14px;
    }
    
    .activities-table td {
        padding: 15px;
        border-bottom: 1px solid #F3F4F6;
    }
    
    .activity-title {
        font-weight: 500;
        color: #1F2937;
    }
    
    .activity-details {
        font-size: 13px;
        color: #6B7280;
        margin-top: 5px;
    }
    
    .status-badge {
        padding: 5px 12px;
        border-radius: 20px;
        font-size: 12px;
        font-weight: 500;
    }
    
    .status-completed {
        background: #D1FAE5;
        color: #065F46;
    }
    
    .status-active {
        background: #FEF3C7;
        color: #92400E;
    }
    
    .status-upcoming {
        background: #DBEAFE;
        color: #1E40AF;
    }
    
    .status-cancelled {
        background: #FECACA;
        color: #991B1B;
    }
    
    .no-activities {
        text-align: center;
        padding: 40px;
        color: #6B7280;
    }
    
    .action-btn {
        padding: 6px 12px;
        border-radius: 5px;
        border: none;
        font-size: 12px;
        cursor: pointer;
        transition: background 0.3s;
    }
    
    .action-btn.view {
        background: #DBEAFE;
        color: #3B82F6;
    }
    
    .action-btn.view:hover {
        background: #BFDBFE;
    }
    
    .error-message {
        background: #FEF2F2;
        color: #DC2626;
        padding: 15px;
        border-radius: 6px;
        margin-bottom: 20px;
        border: 1px solid #FECACA;
    }
    
    
    /* 响应式设计 */
    @media (max-width: 1024px) {
        .stats-cards {
            grid-template-columns: repeat(2, 1fr);
        }
        
        .main-content {
            margin-left: 250px; /* 保持侧边栏宽度 */
        }
    }
    
    @media (max-width: 768px) {
        .container {
            flex-direction: column;
        }
        
        .sidebar {
            position: relative; /* 在小屏幕上改为相对定位 */
            width: 100%;
            height: auto;
            margin-left: 0;
        }
        
        .main-content {
            margin-left: 0; /* 移除左侧边栏的间距 */
            height: auto; /* 高度自适应 */
            overflow-y: visible; /* 允许内容自然流动 */
        }
        
        .stats-cards {
            grid-template-columns: 1fr;
        }
        
        .quick-actions {
            grid-template-columns: 1fr;
        }
        
        .nav-menu {
            overflow-y: visible; /* 在小屏幕上不需要滚动 */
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
        
        .date-display {
            margin-top: 10px;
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
        
        <!-- 可滚动的主内容区 -->
        <div class="main-content">
            <div class="header">
                <div class="welcome">
                    <h1>欢迎回来，<%= realName != null ? realName : username %>！</h1>
                    <p>以下是您的志愿服务概览</p>
                </div>
                <div class="date-display" id="currentDate"></div>
            </div>
            
            <%-- 显示错误信息 --%>
            <c:if test="${not empty error}">
                <div class="error-message">${error}</div>
            </c:if>
            
            <!-- 快速操作卡片 -->
<%--             <div class="quick-actions">
                <div class="action-card" onclick="location.href='<%= request.getContextPath() %>/activities'">
                    <div class="action-icon">
                        <i class="fas fa-search"></i>
                    </div>
                    <div class="action-title">浏览活动</div>
                    <div class="action-desc">发现新的志愿服务机会</div>
                </div>
                
                <div class="action-card" onclick="location.href='<%= request.getContextPath() %>/activities?dateFilter=upcoming'">
                    <div class="action-icon">
                        <i class="fas fa-calendar-check"></i>
                    </div>
                    <div class="action-title">即将开始</div>
                    <div class="action-desc">查看您报名的活动</div>
                </div>
                
                <div class="action-card" onclick="location.href='<%= request.getContextPath() %>/profile'">
                    <div class="action-icon">
                        <i class="fas fa-user-edit"></i>
                    </div>
                    <div class="action-title">更新资料</div>
                    <div class="action-desc">完善个人信息和技能</div>
                </div>
                
                <div class="action-card" onclick="location.href='<%= request.getContextPath() %>/service-record'">
                    <div class="action-icon">
                        <i class="fas fa-chart-line"></i>
                    </div>
                    <div class="action-title">服务统计</div>
                    <div class="action-desc">查看详细的服务记录</div>
                </div>
            </div> --%>
            
            <!-- 统计卡片 -->
            <div class="stats-cards">
                <div class="stat-card hours" onclick="location.href='<%= request.getContextPath() %>/service-record'">
                    <div class="stat-icon">
                        <i class="fas fa-clock fa-2x"></i>
                    </div>
                    <div class="stat-value"><%= String.format("%.1f", monthlyHours) %> 小时</div>
                    <div class="stat-label">本月服务时长</div>
                </div>
                
                <div class="stat-card activities" onclick="location.href='<%= request.getContextPath() %>/profile#service-record'">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-check fa-2x"></i>
                    </div>
                    <div class="stat-value"><%= activityCount %> 个</div>
                    <div class="stat-label">参与活动数</div>
                </div>
                
                <div class="stat-card upcoming" onclick="location.href='<%= request.getContextPath() %>/activities?dateFilter=upcoming'">
                    <div class="stat-icon">
                        <i class="fas fa-calendar-day fa-2x"></i>
                    </div>
                    <div class="stat-value"><%= upcomingCount %> 个</div>
                    <div class="stat-label">即将到来的活动</div>
                </div>
            </div>
            
            <!-- 活动列表 -->
            <div class="activities-section">
                <div class="section-header">
                    <h2 class="section-title">我报名的活动</h2>
                    <a href="<%= request.getContextPath() %>/activities" class="view-all">查看全部</a>
                </div>
                
                <% if (registeredActivities != null && !registeredActivities.isEmpty()) { %>
                    <table class="activities-table">
                        <thead>
                            <tr>
                                <th>活动名称</th>
                                <th>日期时间</th>
                                <th>地点</th>
                                <th>状态</th>
                                <th>操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Activity activity : registeredActivities) { 
                                String statusClass = "";
                                String statusText = "";
                                
                                if ("completed".equals(activity.getStatus())) {
                                    statusClass = "status-completed";
                                    statusText = "已结束";
                                } else if ("active".equals(activity.getStatus())) {
                                    statusClass = "status-active";
                                    statusText = "进行中";
                                } else if ("pending".equals(activity.getStatus())) {
                                    statusClass = "status-upcoming";
                                    statusText = "已报名";
                                } else {
                                    statusClass = "status-cancelled";
                                    statusText = "已取消";
                                }
                            %>
                                <tr>
                                    <td>
                                        <div class="activity-title"><%= activity.getTitle() %></div>
                                        <div class="activity-details"><%= activity.getDescription() != null && activity.getDescription().length() > 50 ? 
                                            activity.getDescription().substring(0, 50) + "..." : activity.getDescription() %></div>
                                    </td>
                                    <td>
                                        <div class="activity-title"><%= dateFormat.format(activity.getStartTime()) %></div>
                                        <div class="activity-details">至 <%= dateFormat.format(activity.getEndTime()) %></div>
                                    </td>
                                    <td><%= activity.getLocation() %></td>
                                    <td>
                                        <span class="status-badge <%= statusClass %>"><%= statusText %></span>
                                    </td>
                                    <td>
                                        <button class="action-btn view" onclick="viewActivityDetail(<%= activity.getId() %>)">查看详情</button>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="no-activities">
                        <i class="fas fa-calendar-times fa-3x" style="color: #D1D5DB; margin-bottom: 15px;"></i>
                        <p>您还没有报名任何活动</p>
                        <a href="<%= request.getContextPath() %>/activities" style="color: #3B82F6; text-decoration: none; margin-top: 10px; display: inline-block;">
                            去活动中心看看 &rarr;
                        </a>
                    </div>
                <% } %>
            </div>
        </div>
    </div>

    <script>    
        // 显示当前日期
        function updateCurrentDate() {
            const now = new Date();
            const options = { 
                year: 'numeric', 
                month: 'long', 
                day: 'numeric', 
                weekday: 'long' 
            };
            document.getElementById('currentDate').textContent = now.toLocaleDateString('zh-CN', options);
        }
        

        // 查看活动详情
        function viewActivityDetail(activityId) {
            // 这里可以跳转到活动详情页面
            // 暂时先跳转到活动中心
            window.location.href = '<%= request.getContextPath() %>/activities';
        }
    </script>
</body>
</html>