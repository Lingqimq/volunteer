package com.volunteer.dao;

import com.volunteer.model.ServiceRecord;
import com.volunteer.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ServiceHoursDAO {
    
    // 获取本月服务时长
    public double getMonthlyServiceHours(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        double hours = 0;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COALESCE(SUM(hours), 0) FROM service_hours " +
                        "WHERE volunteer_id = ? AND MONTH(service_date) = MONTH(CURRENT_DATE()) " +
                        "AND YEAR(service_date) = YEAR(CURRENT_DATE())";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                hours = rs.getDouble(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return hours;
    }
    
    // 获取总服务时长
    public double getTotalServiceHours(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        double hours = 0;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COALESCE(SUM(hours), 0) FROM service_hours WHERE volunteer_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                hours = rs.getDouble(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return hours;
    }
    
 // 在原有的ServiceHoursDAO类中添加以下方法

    /**
     * 获取志愿者的服务记录
     */
    public List<ServiceRecord> getServiceRecordsByVolunteer(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<ServiceRecord> records = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT sh.*, a.title as activity_title, a.start_time as activity_date, a.location " +
                        "FROM service_hours sh " +
                        "JOIN activities a ON sh.activity_id = a.id " +
                        "WHERE sh.volunteer_id = ? " +
                        "ORDER BY sh.service_date DESC, sh.record_time DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                ServiceRecord record = new ServiceRecord();
                record.setId(rs.getInt("id"));
                record.setVolunteerId(rs.getInt("volunteer_id"));
                record.setActivityId(rs.getInt("activity_id"));
                record.setActivityTitle(rs.getString("activity_title"));
                record.setActivityDate(rs.getTimestamp("activity_date"));
                record.setHours(rs.getDouble("hours"));
                record.setLocation(rs.getString("location"));
                record.setRecordTime(rs.getTimestamp("record_time"));
                
                records.add(record);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取服务记录失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return records;
    }

    /**
     * 获取志愿者参与的活动数量
     */
    public int getActivityCount(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(DISTINCT activity_id) FROM service_hours WHERE volunteer_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取活动数量失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return count;
    }
    
    /**
     * 根据筛选条件获取服务记录
     */
    public List<ServiceRecord> getServiceRecordsByVolunteer(int volunteerId, String yearFilter, String monthFilter, String typeFilter) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<ServiceRecord> records = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            StringBuilder sql = new StringBuilder(
                "SELECT sh.*, a.title as activity_title, a.start_time as activity_date, a.location, a.type " +
                "FROM service_hours sh " +
                "JOIN activities a ON sh.activity_id = a.id " +
                "WHERE sh.volunteer_id = ? "
            );
            
            List<Object> params = new ArrayList<>();
            params.add(volunteerId);
            
            // 年份筛选
            if (yearFilter != null && !yearFilter.isEmpty()) {
                sql.append(" AND YEAR(sh.service_date) = ? ");
                params.add(Integer.parseInt(yearFilter));
            }
            
            // 月份筛选
            if (monthFilter != null && !monthFilter.isEmpty()) {
                sql.append(" AND MONTH(sh.service_date) = ? ");
                params.add(Integer.parseInt(monthFilter));
            }
            
            // 类型筛选
            if (typeFilter != null && !typeFilter.isEmpty() && !typeFilter.equals("all")) {
                sql.append(" AND a.type = ? ");
                params.add(typeFilter);
            }
            
            sql.append(" ORDER BY sh.service_date DESC, sh.record_time DESC");
            
            pstmt = conn.prepareStatement(sql.toString());
            
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }
            
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                ServiceRecord record = new ServiceRecord();
                record.setId(rs.getInt("id"));
                record.setVolunteerId(rs.getInt("volunteer_id"));
                record.setActivityId(rs.getInt("activity_id"));
                record.setActivityTitle(rs.getString("activity_title"));
                record.setActivityDate(rs.getTimestamp("activity_date"));
                record.setHours(rs.getDouble("hours"));
                record.setLocation(rs.getString("location"));
                record.setRecordTime(rs.getTimestamp("record_time"));
                
                records.add(record);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取服务记录失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return records;
    }

    /**
     * 获取年度服务统计
     */
    public List<Object[]> getYearlyServiceStats(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Object[]> yearlyStats = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT YEAR(service_date) as year, SUM(hours) as total_hours, COUNT(DISTINCT activity_id) as activity_count " +
                        "FROM service_hours " +
                        "WHERE volunteer_id = ? " +
                        "GROUP BY YEAR(service_date) " +
                        "ORDER BY year DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Object[] stat = new Object[3];
                stat[0] = rs.getInt("year");
                stat[1] = rs.getDouble("total_hours");
                stat[2] = rs.getInt("activity_count");
                yearlyStats.add(stat);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return yearlyStats;
    }

    /**
     * 获取服务类型分布
     */
    public List<Object[]> getServiceTypeDistribution(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Object[]> typeDistribution = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.type, SUM(sh.hours) as total_hours, COUNT(*) as activity_count " +
                        "FROM service_hours sh " +
                        "JOIN activities a ON sh.activity_id = a.id " +
                        "WHERE sh.volunteer_id = ? " +
                        "GROUP BY a.type " +
                        "ORDER BY total_hours DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Object[] distribution = new Object[3];
                distribution[0] = rs.getString("type");
                distribution[1] = rs.getDouble("total_hours");
                distribution[2] = rs.getInt("activity_count");
                typeDistribution.add(distribution);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return typeDistribution;
    }
}