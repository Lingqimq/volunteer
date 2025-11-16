package com.volunteer.dao;

import com.volunteer.model.Volunteer;
import com.volunteer.util.DBUtil;
import java.sql.*;
import java.util.Date;

public class VolunteerDAO {
    
    // 根据用户名查找志愿者
    public Volunteer findByUsername(String username) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Volunteer volunteer = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM volunteers WHERE username = ? AND status = 'active'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                volunteer = new Volunteer();
                volunteer.setId(rs.getInt("id"));
                volunteer.setUsername(rs.getString("username"));
                volunteer.setPassword(rs.getString("password"));
                volunteer.setEmail(rs.getString("email"));
                volunteer.setRealName(rs.getString("real_name"));
                volunteer.setPhone(rs.getString("phone"));
                volunteer.setRegisterTime(rs.getTimestamp("register_time"));
                volunteer.setLastLogin(rs.getTimestamp("last_login"));
                volunteer.setStatus(rs.getString("status"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return volunteer;
    }
    
    // 检查用户名是否存在
    public boolean isUsernameExists(String username) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT id FROM volunteers WHERE username = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();
            
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
    }
    
    // 检查邮箱是否存在
    public boolean isEmailExists(String email) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT id FROM volunteers WHERE email = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, email);
            rs = pstmt.executeQuery();
            
            return rs.next();
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
    }
    
    // 注册新志愿者
    public boolean register(Volunteer volunteer) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO volunteers (username, password, email, real_name, phone) VALUES (?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, volunteer.getUsername());
            pstmt.setString(2, volunteer.getPassword()); // 注意：实际应用中应该加密
            pstmt.setString(3, volunteer.getEmail());
            pstmt.setString(4, volunteer.getRealName());
            pstmt.setString(5, volunteer.getPhone());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }
    
    // 更新最后登录时间
    public void updateLastLogin(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE volunteers SET last_login = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setTimestamp(1, new Timestamp(new Date().getTime()));
            pstmt.setInt(2, volunteerId);
            pstmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }
    
 // 获取志愿者参与的活动数量
    public int getParticipatedActivitiesCount(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int count = 0;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(DISTINCT activity_id) FROM activity_registrations " +
                        "WHERE volunteer_id = ? AND status != 'cancelled'";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return count;
    }
    
 // 在原有的VolunteerDAO类中添加以下方法

    /**
     * 根据ID获取志愿者详细信息
     */
    public Volunteer getVolunteerById(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        Volunteer volunteer = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM volunteers WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            if (rs.next()) {
                volunteer = new Volunteer();
                volunteer.setId(rs.getInt("id"));
                volunteer.setUsername(rs.getString("username"));
                volunteer.setPassword(rs.getString("password"));
                volunteer.setEmail(rs.getString("email"));
                volunteer.setRealName(rs.getString("real_name"));
                volunteer.setPhone(rs.getString("phone"));
                volunteer.setRegisterTime(rs.getTimestamp("register_time"));
                volunteer.setLastLogin(rs.getTimestamp("last_login"));
                volunteer.setStatus(rs.getString("status"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取志愿者信息失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return volunteer;
    }

    /**
     * 更新志愿者基本信息
     */
    public boolean updateVolunteerInfo(int volunteerId, String realName, String phone, String email) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE volunteers SET real_name = ?, phone = ?, email = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, realName);
            pstmt.setString(2, phone);
            pstmt.setString(3, email);
            pstmt.setInt(4, volunteerId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("更新志愿者信息失败", e);
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
    
    /**
     * 更新志愿者密码
     */
    public boolean updatePassword(int volunteerId, String newPassword) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE volunteers SET password = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, newPassword);
            pstmt.setInt(2, volunteerId);
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("更新密码失败", e);
        } finally {
            DBUtil.close(conn, pstmt, null);
        }
    }
}