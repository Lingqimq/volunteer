package com.volunteer.dao;

import com.volunteer.util.DBUtil;
import java.sql.*;

public class ActivityRegistrationDAO {
    
    // 志愿者报名活动
    public boolean registerForActivity(int volunteerId, int activityId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        PreparedStatement pstmt2 = null;
        
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false); // 开始事务
            
            // 检查是否已报名
            String checkSql = "SELECT id FROM activity_registrations WHERE volunteer_id = ? AND activity_id = ? AND status != 'cancelled'";
            pstmt = conn.prepareStatement(checkSql);
            pstmt.setInt(1, volunteerId);
            pstmt.setInt(2, activityId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                // 已报名，不能重复报名
                return false;
            }
            
            // 插入报名记录
            String insertSql = "INSERT INTO activity_registrations (activity_id, volunteer_id, status) VALUES (?, ?, 'registered')";
            pstmt2 = conn.prepareStatement(insertSql);
            pstmt2.setInt(1, activityId);
            pstmt2.setInt(2, volunteerId);
            int affectedRows = pstmt2.executeUpdate();
            
            // 更新活动的当前志愿者数量
            if (affectedRows > 0) {
                String updateSql = "UPDATE activities SET current_volunteers = current_volunteers + 1 WHERE id = ?";
                try (PreparedStatement pstmt3 = conn.prepareStatement(updateSql)) {
                    pstmt3.setInt(1, activityId);
                    pstmt3.executeUpdate();
                }
            }
            
            conn.commit(); // 提交事务
            return affectedRows > 0;
            
        } catch (SQLException e) {
            try {
                if (conn != null) conn.rollback(); // 回滚事务
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (conn != null) conn.setAutoCommit(true);
            } catch (SQLException e) {
                e.printStackTrace();
            }
            DBUtil.close(conn, pstmt, null);
            if (pstmt2 != null) {
                try {
                    pstmt2.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}