package com.volunteer.dao;

import com.volunteer.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SkillDAO {
    
    /**
     * 获取志愿者的技能列表
     */
    public List<String> getSkillsByVolunteer(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<String> skills = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT skill_name FROM volunteer_skills WHERE volunteer_id = ? ORDER BY skill_name";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                skills.add(rs.getString("skill_name"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            throw new RuntimeException("获取技能列表失败", e);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return skills;
    }
    
    /**
     * 更新志愿者的技能
     */
    public boolean updateVolunteerSkills(int volunteerId, String[] skills) {
        Connection conn = null;
        PreparedStatement pstmtDelete = null;
        PreparedStatement pstmtInsert = null;
        
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            
            // 删除现有技能
            String deleteSql = "DELETE FROM volunteer_skills WHERE volunteer_id = ?";
            pstmtDelete = conn.prepareStatement(deleteSql);
            pstmtDelete.setInt(1, volunteerId);
            pstmtDelete.executeUpdate();
            
            // 插入新技能
            if (skills != null && skills.length > 0) {
                String insertSql = "INSERT INTO volunteer_skills (volunteer_id, skill_name) VALUES (?, ?)";
                pstmtInsert = conn.prepareStatement(insertSql);
                
                for (String skill : skills) {
                    if (skill != null && !skill.trim().isEmpty()) {
                        pstmtInsert.setInt(1, volunteerId);
                        pstmtInsert.setString(2, skill.trim());
                        pstmtInsert.addBatch();
                    }
                }
                pstmtInsert.executeBatch();
            }
            
            conn.commit();
            return true;
            
        } catch (SQLException e) {
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            throw new RuntimeException("更新技能失败", e);
        } finally {
            try {
                if (conn != null) conn.setAutoCommit(true);
            } catch (SQLException e) {
                e.printStackTrace();
            }
            DBUtil.close(conn, pstmtDelete, null);
            if (pstmtInsert != null) {
                try {
                    pstmtInsert.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
    
    /**
     * 获取所有可选的技能
     */
    public List<String> getAllAvailableSkills() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<String> skills = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT DISTINCT skill_name FROM volunteer_skills ORDER BY skill_name";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                skills.add(rs.getString("skill_name"));
            }
            
            // 添加一些默认技能
            skills.add("急救知识");
            skills.add("外语能力");
            skills.add("组织协调");
            skills.add("沟通表达");
            skills.add("团队合作");
            skills.add("项目管理");
            skills.add("教学培训");
            skills.add("心理咨询");
            skills.add("医疗护理");
            skills.add("环境保护");
            skills.add("动物保护");
            skills.add("儿童教育");
            skills.add("老年关怀");
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return skills;
    }
}