<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.volunteer.model.Activity" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="com.volunteer.util.ActivityUtil" %>
<%@ page import="com.volunteer.model.Volunteer" %>
<%@ page import="java.util.List" %>
<%@ include file="navbar.jsp" %>

<%
    Activity activity = (Activity) request.getAttribute("activity");
    List<Activity> recentActivities = (List<Activity>) request.getAttribute("recentActivities");
    
    // 直接从请求属性获取报名状态
    Boolean isRegistered = (Boolean) request.getAttribute("isRegistered");
    if (isRegistered == null) {
        isRegistered = false;
    }
    
    if (activity == null) {
        response.sendRedirect(request.getContextPath() + "/activities");
        return;
    }
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm");
    SimpleDateFormat dateOnlyFormat = new SimpleDateFormat("yyyy年MM月dd日");
    SimpleDateFormat timeFormat = new SimpleDateFormat("HH:mm");
    SimpleDateFormat weekdayFormat = new SimpleDateFormat("EEEE");
    SimpleDateFormat shortDateFormat = new SimpleDateFormat("MM/dd");
    
    // 计算报名进度
    double progressPercent = 0;
    if (activity.getRequiredVolunteers() > 0) {
        progressPercent = (double) activity.getCurrentVolunteers() / activity.getRequiredVolunteers() * 100;
    }
    
    // 计算活动持续时间（小时）
    double duration = 0;
    if (activity.getStartTime() != null && activity.getEndTime() != null) {
        long diff = activity.getEndTime().getTime() - activity.getStartTime().getTime();
        duration = (double) diff / (1000 * 60 * 60); // 转换为小时
        // 四舍五入保留1位小数
        duration = Math.round(duration * 10) / 10.0;
    }
    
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
%>

<html>
<head>
    <title><%= activity.getTitle() %> - 活动详情</title>
    <style>
        .activity-detail-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 20px;
        }
        
        .back-button {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 20px;
            background: #6B7280;
            color: white;
            text-decoration: none;
            border-radius: 6px;
            transition: background 0.3s;
            margin-bottom: 20px;
            font-size: 14px;
        }
        
        .back-button:hover {
            background: #4B5563;
            color: white;
            text-decoration: none;
        }
        
        .activity-header {
            background: white;
            border-radius: 12px;
            padding: 30px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            margin-bottom: 30px;
            position: relative;
        }
        
        .activity-badge {
            position: absolute;
            top: 20px;
            right: 20px;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 500;
        }
        
        .activity-title {
            font-size: 32px;
            font-weight: 700;
            color: #1F2937;
            margin-bottom: 15px;
            line-height: 1.2;
            max-width: 80%;
        }
        
        .activity-meta {
            display: flex;
            gap: 20px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }
        
        .meta-badge {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 8px 16px;
            background: #F3F4F6;
            border-radius: 20px;
            font-size: 14px;
            color: #4B5563;
        }
        
        .progress-section {
            margin: 25px 0;
        }
        
        .progress-info {
            display: flex;
            justify-content: space-between;
            margin-bottom: 8px;
            font-size: 14px;
            color: #6B7280;
        }
        
        .progress-bar {
            height: 8px;
            background: #E5E7EB;
            border-radius: 4px;
            overflow: hidden;
        }
        
        .progress {
            height: 100%;
            border-radius: 4px;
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
        
        .status-available {
            background: #10B981;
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
        
        .activity-content {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 30px;
        }
        
        .content-card {
            background: white;
            border-radius: 12px;
            padding: 25px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
            margin-bottom: 20px;
        }
        
        .card-title {
            font-size: 20px;
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #F3F4F6;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .card-title i {
            color: #3B82F6;
        }
        
        .description-text {
            line-height: 1.7;
            color: #4B5563;
            font-size: 15px;
            white-space: pre-line;
        }
        
        .detail-list {
            display: flex;
            flex-direction: column;
            gap: 15px;
        }
        
        .detail-item {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            padding: 15px;
            background: #F8F9FA;
            border-radius: 8px;
            transition: background 0.3s;
        }
        
        .detail-item:hover {
            background: #F1F5F9;
        }
        
        .detail-icon {
            width: 20px;
            text-align: center;
            color: #3B82F6;
            margin-top: 2px;
            flex-shrink: 0;
        }
        
        .detail-content {
            flex: 1;
        }
        
        .detail-label {
            font-weight: 500;
            color: #374151;
            margin-bottom: 4px;
            font-size: 14px;
        }
        
        .detail-value {
            color: #1F2937;
            font-size: 16px;
            font-weight: 500;
        }
        
        .action-section {
            display: flex;
            gap: 15px;
            margin-top: 25px;
        }
        
        .btn-primary {
            flex: 2;
            padding: 12px 24px;
            background: #F59E0B;
            color: white;
            border: none;
            border-radius: 8px;
            font-weight: 500;
            cursor: pointer;
            transition: background 0.3s;
            font-size: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        
        .btn-primary:hover {
            background: #D97706;
        }
        
        .btn-primary:disabled {
            background: #9CA3AF;
            cursor: not-allowed;
        }
        
        .btn-secondary {
            flex: 1;
            padding: 12px 24px;
            background: white;
            color: #3B82F6;
            border: 1px solid #3B82F6;
            border-radius: 8px;
            font-weight: 500;
            cursor: pointer;
            transition: all 0.3s;
            font-size: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            text-decoration: none;
        }
        
        .btn-secondary:hover {
            background: #3B82F6;
            color: white;
            text-decoration: none;
        }
        
        .btn-registered {
            flex: 1;
            padding: 12px 24px;
            background: #3B82F6;
            color: white;
            border: none;
            border-radius: 8px;
            font-weight: 500;
            cursor: default;
            font-size: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }
        
        .requirements-list {
            list-style: none;
            padding: 0;
        }
        
        .requirements-list li {
            padding: 8px 0;
            border-bottom: 1px solid #F3F4F6;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .requirements-list li:last-child {
            border-bottom: none;
        }
        
        .requirements-list i {
            color: #10B981;
            width: 16px;
        }
        
        .organizer-info {
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 15px;
            background: #F8F9FA;
            border-radius: 8px;
            margin-top: 20px;
        }
        
        .organizer-avatar {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: #3B82F6;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 20px;
        }
        
        .organizer-details h4 {
            margin: 0 0 5px 0;
            color: #1F2937;
        }
        
        .organizer-details p {
            margin: 0;
            color: #6B7280;
            font-size: 14px;
        }
        
        .activity-image {
            width: 100%;
            height: 200px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 64px;
            margin-bottom: 20px;
        }
        
        /* 活动列表侧边栏样式 */
        .activities-sidebar {
            width: 320px;
            background: white;
            padding: 20px 0;
            box-shadow: 2px 0 10px rgba(0, 0, 0, 0.05);
            display: flex;
            flex-direction: column;
            height: 100vh;
            position: fixed;
            left: 0;
            top: 0;
            z-index: 1000;
            overflow: hidden;
        }
        
        .sidebar-header {
            padding: 0 20px 20px;
            border-bottom: 1px solid #E5E7EB;
            margin-bottom: 15px;
        }
        
        .sidebar-header h2 {
            font-size: 18px;
            font-weight: 600;
            color: #1F2937;
            margin-bottom: 5px;
        }
        
        .sidebar-header p {
            font-size: 14px;
            color: #6B7280;
        }
        
        .activities-list {
            flex: 1;
            overflow-y: auto;
            padding: 0 10px;
        }
        
        .activity-sidebar-item {
            display: flex;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 10px;
            cursor: pointer;
            transition: all 0.3s;
            border: 1px solid transparent;
        }
        
        .activity-sidebar-item:hover {
            background: #F3F4F6;
        }
        
        .activity-sidebar-item.active {
            background: #EFF6FF;
            border-color: #3B82F6;
        }
        
        .activity-sidebar-icon {
            width: 40px;
            height: 40px;
            border-radius: 8px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            margin-right: 12px;
            flex-shrink: 0;
        }
        
        .activity-sidebar-content {
            flex: 1;
            min-width: 0;
        }
        
        .activity-sidebar-title {
            font-size: 14px;
            font-weight: 500;
            color: #1F2937;
            margin-bottom: 5px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .activity-sidebar-meta {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 12px;
            color: #6B7280;
        }
        
        .activity-sidebar-date {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .activity-sidebar-location {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        
        .sidebar-footer {
            padding: 15px 20px;
            border-top: 1px solid #E5E7EB;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .view-all-link {
            color: #3B82F6;
            text-decoration: none;
            font-size: 14px;
            display: flex;
            align-items: center;
            gap: 5px;
        }
        
        .view-all-link:hover {
            text-decoration: underline;
        }
        
        @media (max-width: 768px) {
            .activity-content {
                grid-template-columns: 1fr;
            }
            
            .activity-meta {
                flex-direction: column;
                gap: 10px;
            }
            
            .activity-title {
                font-size: 24px;
                max-width: 100%;
            }
            
            .action-section {
                flex-direction: column;
            }
            
            .activities-sidebar {
                width: 100%;
                position: static;
                height: auto;
            }
        }
    </style>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>
    <div class="container">
        <!-- 活动列表侧边栏 -->
        <div class="activities-sidebar">
            <div class="sidebar-header">
                <h2>志愿活动</h2>
                <p>浏览其他活动</p>
            </div>
            
            <div class="activities-list">
                <% if (recentActivities != null && !recentActivities.isEmpty()) { %>
                    <% for (Activity recentActivity : recentActivities) { 
                        boolean isCurrentActivity = recentActivity.getId() == activity.getId();
                        double recentProgressPercent = 0;
                        if (recentActivity.getRequiredVolunteers() > 0) {
                            recentProgressPercent = (double) recentActivity.getCurrentVolunteers() / recentActivity.getRequiredVolunteers() * 100;
                        }
                        
                        String recentStatusClass = "status-available";
                        if (recentProgressPercent >= 100) {
                            recentStatusClass = "status-full";
                        } else if (recentProgressPercent >= 80) {
                            recentStatusClass = "status-limited";
                        }
                    %>
                        <div class="activity-sidebar-item <%= isCurrentActivity ? "active" : "" %>" 
                             onclick="navigateTo('<%= request.getContextPath() %>/activity-detail?id=<%= recentActivity.getId() %>')">
                            <div class="activity-sidebar-icon">
                                <i class="fas <%= ActivityUtil.getActivityIcon(recentActivity.getType()) %>"></i>
                            </div>
                            <div class="activity-sidebar-content">
                                <div class="activity-sidebar-title"><%= recentActivity.getTitle() %></div>
                                <div class="activity-sidebar-meta">
                                    <div class="activity-sidebar-date">
                                        <i class="far fa-calendar"></i>
                                        <span><%= shortDateFormat.format(recentActivity.getStartTime()) %></span>
                                    </div>
                                    <div class="activity-sidebar-location">
                                        <i class="fas fa-map-marker-alt"></i>
                                        <span><%= recentActivity.getLocation() %></span>
                                    </div>
                                </div>
                            </div>
                            <span class="activity-badge <%= recentStatusClass %>" style="font-size: 10px; padding: 2px 6px;">
                                <%= recentProgressPercent >= 100 ? "已报满" : (recentProgressPercent >= 80 ? "紧张" : "可报名") %>
                            </span>
                        </div>
                    <% } %>
                <% } else { %>
                    <div style="text-align: center; padding: 20px; color: #6B7280;">
                        <i class="fas fa-calendar-times" style="font-size: 24px; margin-bottom: 10px;"></i>
                        <p>暂无其他活动</p>
                    </div>
                <% } %>
            </div>
            
            <div class="sidebar-footer">
                <a href="<%= request.getContextPath() %>/activities" class="view-all-link">
                    <i class="fas fa-list"></i> 查看所有活动
                </a>
                <div class="user-info-mini">
                    <span class="user-name-mini"><%= realName != null ? realName : username %></span>
                </div>
            </div>
        </div>
        
        <!-- 主内容区 -->
        <div class="main-content" style="margin-left: 320px;">
            <a href="<%= request.getContextPath() %>/activities" class="back-button">
                <i class="fas fa-arrow-left"></i> 返回活动列表
            </a>
            
            <div class="activity-detail-container">
                <div class="activity-header">
                    <span class="activity-badge <%= statusClass %>"><%= statusText %></span>
                    <h1 class="activity-title"><%= activity.getTitle() %></h1>
                    
                    <div class="activity-meta">
                        <div class="meta-badge">
                            <i class="fas <%= ActivityUtil.getActivityIcon(activity.getType()) %>"></i>
                            <span><%= ActivityUtil.getTypeDisplayName(activity.getType()) %></span>
                        </div>
                        <div class="meta-badge">
                            <i class="fas fa-map-marker-alt"></i>
                            <span><%= activity.getLocation() %></span>
                        </div>
                        <div class="meta-badge">
                            <i class="fas fa-users"></i>
                            <span><%= activity.getCurrentVolunteers() %>/<%= activity.getRequiredVolunteers() %> 人</span>
                        </div>
                        <div class="meta-badge">
                            <i class="fas fa-clock"></i>
                            <span><%= duration %> 小时</span>
                        </div>
                    </div>
                    
                    <div class="progress-section">
                        <div class="progress-info">
                            <span>报名进度</span>
                            <span><%= String.format("%.0f", progressPercent) %>% (<%= activity.getCurrentVolunteers() %>/<%= activity.getRequiredVolunteers() %>)</span>
                        </div>
                        <div class="progress-bar">
                            <div class="progress <%= progressClass %>" style="width: <%= progressPercent %>%"></div>
                        </div>
                    </div>
                    
                    <div class="action-section">
                        <% if (isRegistered) { %>
                            <button class="btn-registered" disabled>
                                <i class="fas fa-check-circle"></i> 已报名
                            </button>
                        <% } else if (progressPercent >= 100) { %>
                            <button class="btn-primary" disabled>
                                <i class="fas fa-times-circle"></i> 已报满
                            </button>
                        <% } else { %>
                            <form method="post" action="<%= request.getContextPath() %>/register-activity" style="display: contents;">
                                <input type="hidden" name="activityId" value="<%= activity.getId() %>">
                                <button type="submit" class="btn-primary">
                                    <i class="fas fa-user-plus"></i> 立即报名
                                </button>
                            </form>
                        <% } %>
                        <a href="<%= request.getContextPath() %>/activities" class="btn-secondary">
                            <i class="fas fa-calendar-alt"></i> 更多活动
                        </a>
                    </div>
                </div>
                
                <div class="activity-content">
                    <div>
                        <div class="content-card">
                            <h3 class="card-title">
                                <i class="fas fa-info-circle"></i> 活动介绍
                            </h3>
                            <div class="activity-image">
                                <i class="fas <%= ActivityUtil.getActivityIcon(activity.getType()) %>"></i>
                            </div>
                            <div class="description-text">
                                <%= activity.getDescription() %>
                            </div>
                        </div>
                        
                        <div class="content-card">
                            <h3 class="card-title">
                                <i class="fas fa-tasks"></i> 志愿者要求
                            </h3>
                            <ul class="requirements-list">
                                <li><i class="fas fa-check"></i> 年满18周岁</li>
                                <li><i class="fas fa-check"></i> 具备良好的沟通能力</li>
                                <li><i class="fas fa-check"></i> 能够遵守活动安排</li>
                                <li><i class="fas fa-check"></i> 准时到达活动地点</li>
                                <% if ("environmental".equals(activity.getType())) { %>
                                    <li><i class="fas fa-check"></i> 能够适应户外工作环境</li>
                                <% } else if ("elderly".equals(activity.getType())) { %>
                                    <li><i class="fas fa-check"></i> 有耐心，善于与老年人沟通</li>
                                <% } else if ("education".equals(activity.getType())) { %>
                                    <li><i class="fas fa-check"></i> 有教学经验者优先</li>
                                <% } %>
                	          </ul>
                        </div>
                    </div>
                    
                    <div>
              		   <div class="content-card">
                            <h3 class="card-title">
                                <i class="fas fa-calendar-check"></i> 活动信息
                            </h3>
                            <div class="detail-list">
                                <div class="detail-item">
                                    <div class="detail-icon">
                                        <i class="fas fa-calendar-day"></i>
                                    </div>
                                    <div class="detail-content">
                                        <div class="detail-label">活动日期</div>
                                        <div class="detail-value">
                                            <%= dateOnlyFormat.format(activity.getStartTime()) %> 
                                            (<%= weekdayFormat.format(activity.getStartTime()) %>)
                                        </div>
                                    </div>
                                </div>
                                
                                <div class="detail-item">
                                    <div class="detail-icon">
                                        <i class="fas fa-clock"></i>
                                    </div>
                                    <div class="detail-content">
                                        <div class="detail-label">活动时间</div>
                                        <div class="detail-value">
                                            <%= timeFormat.format(activity.getStartTime()) %> - <%= timeFormat.format(activity.getEndTime()) %>
                                        </div>
                                    </div>
                                </div>
                                
                                <div class="detail-item">
                                    <div class="detail-icon">
                                        <i class="fas fa-map-marker-alt"></i>
                                    </div>
                                    <div class="detail-content">
                                        <div class="detail-label">活动地点</div>
                                        <div class="detail-value"><%= activity.getLocation() %></div>
                                    </div>
                                </div>
                                
                                <div class="detail-item">
                                    <div class="detail-icon">
                                        <i class="fas fa-user-friends"></i>
                                    </div>
                                    <div class="detail-content">
                                        <div class="detail-label">招募人数</div>
                                        <div class="detail-value"><%= activity.getRequiredVolunteers() %> 人</div>
                                    </div>
                                </div>
                                
                                <div class="detail-item">
                                    <div class="detail-icon">
                                        <i class="fas fa-tag"></i>
                                    </div>
                                    <div class="detail-content">
                                        <div class="detail-label">活动类型</div>
                                        <div class="detail-value"><%= ActivityUtil.getTypeDisplayName(activity.getType()) %></div>
                                    </div>
                                </div>
                                
                                <div class="detail-item">
                                    <div class="detail-icon">
                                        <i class="fas fa-hourglass-half"></i>
                                    </div>
                                    <div class="detail-content">
                                        <div class="detail-label">服务时长</div>
                                        <div class="detail-value"><%= duration %> 小时</div>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <div class="content-card">
                            <h3 class="card-title">
                                <i class="fas fa-user-tie"></i> 组织者信息
                            </h3>
                            <div class="organizer-info">
                                <div class="organizer-avatar">
                                    <i class="fas fa-user"></i>
                                </div>
                                <div class="organizer-details">
                                    <h4>志愿者服务中心</h4>
                                    <p>活动组织者</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        function navigateTo(url) {
            window.location.href = url;
        }
        
        // 为所有详情项添加点击效果
        document.querySelectorAll('.detail-item').forEach(item => {
            item.addEventListener('click', function() {
                this.style.transform = 'scale(0.98)';
                setTimeout(() => {
                    this.style.transform = 'scale(1)';
                }, 150);
            });
        });
        
        // 侧边栏活动项点击效果
        document.querySelectorAll('.activity-sidebar-item').forEach(item => {
            item.addEventListener('click', function() {
                // 移除所有active类
                document.querySelectorAll('.activity-sidebar-item').forEach(sideItem => {
                    sideItem.classList.remove('active');
                });
                // 为当前项添加active类
                this.classList.add('active');
            });
        });
    </script>
</body>
</html>