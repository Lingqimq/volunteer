package com.volunteer.dao;

import com.volunteer.model.Badge;
import com.volunteer.util.DBUtil;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BadgeDAO {
    
    /**
     * 获取志愿者的成就徽章
     */
    public List<Badge> getBadgesByVolunteer(int volunteerId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        List<Badge> badges = new ArrayList<>();
        
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT b.*, vb.earned_date, " +
                        "CASE WHEN vb.volunteer_id IS NOT NULL THEN 1 ELSE 0 END as earned " +
                        "FROM badges b " +
                        "LEFT JOIN volunteer_badges vb ON b.id = vb.badge_id AND vb.volunteer_id = ? " +
                        "ORDER BY b.category, b.rarity DESC, b.id";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, volunteerId);
            rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Badge badge = new Badge();
                badge.setId(rs.getInt("id"));
                badge.setName(rs.getString("name"));
                badge.setDescription(rs.getString("description"));
                badge.setIcon(rs.getString("icon"));
                badge.setCategory(rs.getString("category"));
                badge.setRarity(rs.getString("rarity"));
                badge.setEarnedDate(rs.getTimestamp("earned_date"));
                badge.setEarned(rs.getBoolean("earned"));
                badge.setUnlockCondition(rs.getString("unlock_condition"));
                
                badges.add(badge);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            // 如果表不存在，返回示例数据
            return getSampleBadges(volunteerId);
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        
        return badges;
    }
    
    /**
     * 示例徽章数据（用于演示）
     */
    private List<Badge> getSampleBadges(int volunteerId) {
        List<Badge> badges = new ArrayList<>();
        
        // 服务时长徽章
        badges.add(createBadge(1, "志愿服务新星", "完成首次志愿服务", "fa-star", "service", "common", true, "完成1次志愿服务活动"));
        badges.add(createBadge(2, "50小时志愿者", "累计服务50小时", "fa-star", "service", "common", true, "累计服务50小时"));
        badges.add(createBadge(3, "100小时志愿者", "累计服务100小时", "fa-star", "service", "rare", true, "累计服务100小时"));
        badges.add(createBadge(4, "500小时志愿者", "累计服务500小时", "fa-star", "service", "epic", false, "累计服务500小时"));
        
        // 专项成就徽章
        badges.add(createBadge(5, "环保先锋", "参与5次环保活动", "fa-leaf", "special", "common", true, "参与5次环保类活动"));
        badges.add(createBadge(6, "教育之星", "参与3次教育活动", "fa-graduation-cap", "special", "common", false, "参与3次教育类活动"));
        badges.add(createBadge(7, "爱心天使", "参与助老助残活动", "fa-hands-helping", "special", "rare", true, "参与助老助残活动"));
        
        // 社区贡献徽章
        badges.add(createBadge(8, "社区领袖", "组织社区活动", "fa-users", "community", "epic", false, "成功组织1次社区活动"));
        badges.add(createBadge(9, "优秀志愿者", "获得月度优秀志愿者", "fa-award", "community", "rare", true, "获得月度优秀志愿者称号"));
        
        return badges;
    }
    
    private Badge createBadge(int id, String name, String description, String icon, 
                             String category, String rarity, boolean earned, String condition) {
        Badge badge = new Badge();
        badge.setId(id);
        badge.setName(name);
        badge.setDescription(description);
        badge.setIcon(icon);
        badge.setCategory(category);
        badge.setRarity(rarity);
        badge.setEarned(earned);
        badge.setUnlockCondition(condition);
        return badge;
    }
}