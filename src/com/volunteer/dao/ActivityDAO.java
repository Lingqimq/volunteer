package com.volunteer.dao;

import com.volunteer.model.Activity;
import com.volunteer.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ActivityDAO {
    
    /**
     * 根据筛选条件获取活动列表
     */
    public List<Activity> getActivitiesByFilters(String keyword, String dateFilter, String typeFilter, String locationFilter) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Activity> activities = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            
            // 构建基础SQL
            StringBuilder sql = new StringBuilder(
                "SELECT * FROM activities WHERE status IN ('pending', 'active') "
            );
            List<Object> params = new ArrayList<>();
            
            // 关键词搜索
            if (keyword != null && !keyword.trim().isEmpty()) {
                sql.append(" AND (title LIKE ? OR description LIKE ? OR location LIKE ?) ");
                String likeKeyword = "%" + keyword + "%";
                params.add(likeKeyword);
                params.add(likeKeyword);
                params.add(likeKeyword);
            }
            
            // 日期筛选
            if (dateFilter != null && !dateFilter.equals("all")) {
                switch (dateFilter) {
                    case "thisWeek":
                        sql.append(" AND start_time BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY) ");
                        break;
                    case "thisMonth":
                        sql.append(" AND start_time BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY) ");
                        break;
                    case "upcoming":
                        sql.append(" AND start_time > NOW() ");
                        break;
                    case "past":
                        sql.append(" AND start_time < NOW() ");
                        break;
                }
            }
            
            // 类型筛选
            if (typeFilter != null && !typeFilter.equals("all")) {
                sql.append(" AND type = ? ");
                params.add(typeFilter);
            }
            
            // 地点筛选
            if (locationFilter != null && !locationFilter.equals("all")) {
                sql.append(" AND location LIKE ? ");
                params.add("%" + locationFilter + "%");
            }
            
            sql.append(" ORDER BY start_time ASC, created_time DESC");
            
            pstmt = conn.prepareStatement(sql.toString());
            
            // 设置参数
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }
            
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                activities.add(mapResultSetToActivity(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取活动列表失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return activities;
    }
    
    /**
     * 根据ID获取活动详情
     */
    public Activity getActivityById(int activityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Activity activity = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM activities WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, activityId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                activity = mapResultSetToActivity(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取活动详情失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return activity;
    }
    
    /**
     * 获取热门活动列表（按报名人数排序）
     */
    public List<Activity> getPopularActivities(int limit) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Activity> activities = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM activities WHERE status IN ('pending', 'active') " +
                        "AND start_time > NOW() " +
                        "ORDER BY current_volunteers DESC, required_volunteers DESC " +
                        "LIMIT ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                activities.add(mapResultSetToActivity(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取热门活动失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return activities;
    }
    
    /**
     * 获取即将开始的活动列表
     */
    public List<Activity> getUpcomingActivities(int limit) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Activity> activities = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM activities WHERE status = 'pending' " +
                        "AND start_time > NOW() " +
                        "ORDER BY start_time ASC " +
                        "LIMIT ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                activities.add(mapResultSetToActivity(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取即将开始活动失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return activities;
    }
    
    /**
     * 检查用户是否已报名某个活动
     */
    public boolean isVolunteerRegistered(int volunteerId, int activityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT id FROM activity_registrations " +
                        "WHERE volunteer_id = ? AND activity_id = ? AND status != 'cancelled'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            pstmt.setInt(2, activityId);
            rs = pstmt.executeQuery();
            
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("检查报名状态失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
    }
    
 // 添加静态方法
    public static boolean checkVolunteerRegistration(int volunteerId, int activityId) {
        ActivityDAO dao = new ActivityDAO();
        return dao.isVolunteerRegistered(volunteerId, activityId);
    }
    
    /**
     * 获取志愿者报名的活动列表
     */
    public List<Activity> getRegisteredActivities(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Activity> activities = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.* FROM activities a " +
                        "JOIN activity_registrations ar ON a.id = ar.activity_id " +
                        "WHERE ar.volunteer_id = ? AND ar.status != 'cancelled' " +
                        "ORDER BY a.start_time DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                activities.add(mapResultSetToActivity(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取已报名活动失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return activities;
    }
    
    /**
     * 获取志愿者即将开始的活动数量
     */
    public int getUpcomingActivitiesCount(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM activities a " +
                        "JOIN activity_registrations ar ON a.id = ar.activity_id " +
                        "WHERE ar.volunteer_id = ? AND ar.status = 'registered' " +
                        "AND a.start_time > NOW() AND a.status = 'pending'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取即将开始活动数量失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return count;
    }
    
    /**
     * 创建新活动
     */
    public boolean createActivity(Activity activity) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO activities (title, description, start_time, end_time, " +
                        "location, required_volunteers, type, created_by) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, activity.getTitle());
            pstmt.setString(2, activity.getDescription());
            pstmt.setTimestamp(3, new Timestamp(activity.getStartTime().getTime()));
            pstmt.setTimestamp(4, new Timestamp(activity.getEndTime().getTime()));
            pstmt.setString(5, activity.getLocation());
            pstmt.setInt(6, activity.getRequiredVolunteers());
            pstmt.setString(7, activity.getType());
            pstmt.setInt(8, activity.getCreatedBy());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("创建活动失败", e);
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
    
    /**
     * 更新活动信息
     */
    public boolean updateActivity(Activity activity) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE activities SET title = ?, description = ?, start_time = ?, " +
                        "end_time = ?, location = ?, required_volunteers = ?, type = ?, " +
                        "status = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, activity.getTitle());
            pstmt.setString(2, activity.getDescription());
            pstmt.setTimestamp(3, new Timestamp(activity.getStartTime().getTime()));
            pstmt.setTimestamp(4, new Timestamp(activity.getEndTime().getTime()));
            pstmt.setString(5, activity.getLocation());
            pstmt.setInt(6, activity.getRequiredVolunteers());
            pstmt.setString(7, activity.getType());
            pstmt.setString(8, activity.getStatus());
            pstmt.setInt(9, activity.getId());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("更新活动失败", e);
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
    
    /**
     * 更新活动状态
     */
    public boolean updateActivityStatus(int activityId, String status) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE activities SET status = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, status);
            pstmt.setInt(2, activityId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("更新活动状态失败", e);
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
    
    /**
     * 删除活动（软删除，更新状态为 cancelled）
     */
    public boolean deleteActivity(int activityId) {
        return updateActivityStatus(activityId, "cancelled");
    }
    
    /**
     * 获取活动统计信息
     */
    public ActivityStats getActivityStats() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        ActivityStats stats = new ActivityStats();
        
        try {
            conn = DBUtil.getConnection();
            
            // 总活动数
            String sql = "SELECT COUNT(*) as total, " +
                        "SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending, " +
                        "SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) as active, " +
                        "SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) as completed " +
                        "FROM activities";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                stats.setTotalActivities(rs.getInt("total"));
                stats.setPendingActivities(rs.getInt("pending"));
                stats.setActiveActivities(rs.getInt("active"));
                stats.setCompletedActivities(rs.getInt("completed"));
            }
            
            DBUtil.close(null, pstmt, rs);
            
            // 获取各类型活动数量
            sql = "SELECT type, COUNT(*) as count FROM activities GROUP BY type";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                stats.getActivityTypeCounts().put(rs.getString("type"), rs.getInt("count"));
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取活动统计信息失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return stats;
    }
    
    /**
     * 检查活动是否可报名
     */
    public boolean isActivityAvailable(int activityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT id FROM activities WHERE id = ? " +
                        "AND status = 'pending' " +
                        "AND start_time > NOW() " +
                        "AND current_volunteers < required_volunteers";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, activityId);
            rs = pstmt.executeQuery();
            
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("检查活动可用性失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
    }
    
    /**
     * 增加活动当前志愿者数量
     */
    public boolean incrementCurrentVolunteers(int activityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE activities SET current_volunteers = current_volunteers + 1 " +
                        "WHERE id = ? AND current_volunteers < required_volunteers";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, activityId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("增加活动志愿者数量失败", e);
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
    
    /**
     * 减少活动当前志愿者数量
     */
    public boolean decrementCurrentVolunteers(int activityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE activities SET current_volunteers = current_volunteers - 1 " +
                        "WHERE id = ? AND current_volunteers > 0";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, activityId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("减少活动志愿者数量失败", e);
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
    
    public List<Activity> getRecentActivities(int limit) {
        
        List<Activity> activities = new ArrayList<>();
        String sql = "SELECT * FROM activities WHERE start_time > NOW() ORDER BY start_time ASC LIMIT ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, limit);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                activities.add(mapResultSetToActivity(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return activities;
    }
    
    public static List<Activity> getRecentActivitiesStatic(int limit) {
        ActivityDAO dao = new ActivityDAO();
        return dao.getRecentActivities(limit);
    }
    
    /**
     * 从ResultSet映射到Activity对象
     */
    private Activity mapResultSetToActivity(ResultSet rs) throws SQLException {
        Activity activity = new Activity();
        activity.setId(rs.getInt("id"));
        activity.setTitle(rs.getString("title"));
        activity.setDescription(rs.getString("description"));
        activity.setStartTime(rs.getTimestamp("start_time"));
        activity.setEndTime(rs.getTimestamp("end_time"));
        activity.setLocation(rs.getString("location"));
        activity.setRequiredVolunteers(rs.getInt("required_volunteers"));
        activity.setCurrentVolunteers(rs.getInt("current_volunteers"));
        activity.setStatus(rs.getString("status"));
        activity.setType(rs.getString("type"));
        activity.setCreatedTime(rs.getTimestamp("created_time"));
        activity.setCreatedBy(rs.getInt("created_by"));
        return activity;
    }
    
    /**
     * 活动统计信息内部类
     */
    public static class ActivityStats {
        private int totalActivities;
        private int pendingActivities;
        private int activeActivities;
        private int completedActivities;
        private java.util.Map<String, Integer> activityTypeCounts = new java.util.HashMap<>();
        
        // Getter and Setter methods
        public int getTotalActivities() { return totalActivities; }
        public void setTotalActivities(int totalActivities) { this.totalActivities = totalActivities; }
        
        public int getPendingActivities() { return pendingActivities; }
        public void setPendingActivities(int pendingActivities) { this.pendingActivities = pendingActivities; }
        
        public int getActiveActivities() { return activeActivities; }
        public void setActiveActivities(int activeActivities) { this.activeActivities = activeActivities; }
        
        public int getCompletedActivities() { return completedActivities; }
        public void setCompletedActivities(int completedActivities) { this.completedActivities = completedActivities; }
        
        public java.util.Map<String, Integer> getActivityTypeCounts() { return activityTypeCounts; }
        public void setActivityTypeCounts(java.util.Map<String, Integer> activityTypeCounts) { this.activityTypeCounts = activityTypeCounts; }
    }
    
    
}