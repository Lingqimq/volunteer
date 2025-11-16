package com.volunteer.util;

import java.util.LinkedHashMap;
import java.util.Map;

public class ActivityUtil {
    
    // 私有构造方法，防止实例化
    private ActivityUtil() {}
    
    /**
     * 获取活动类型显示名称
     */
    public static String getTypeDisplayName(String type) {
        if (type == null) return "其他";
        
        switch (type) {
            case "environmental": return "环保";
            case "education": return "教育";
            case "elderly": return "助老";
            case "medical": return "医疗";
            case "animal": return "动物保护";
            case "community": return "社区服务";
            case "emergency": return "应急服务";
            case "cultural": return "文化传播";
            default: return "其他";
        }
    }
    
    /**
     * 获取活动图标类名
     */
    public static String getActivityIcon(String type) {
        if (type == null) return "fa-hands-helping";
        
        switch (type) {
            case "environmental": return "fa-leaf";
            case "education": return "fa-graduation-cap";
            case "elderly": return "fa-hands-helping";
            case "medical": return "fa-heartbeat";
            case "animal": return "fa-paw";
            case "community": return "fa-users";
            case "emergency": return "fa-first-aid";
            case "cultural": return "fa-monument";
            default: return "fa-hands-helping";
        }
    }
    
    /**
     * 获取活动类型颜色
     */
    public static String getActivityColor(String type) {
        if (type == null) return "#6B7280";
        
        switch (type) {
            case "environmental": return "#10B981"; // 绿色
            case "education": return "#3B82F6";     // 蓝色
            case "elderly": return "#F59E0B";       // 橙色
            case "medical": return "#EF4444";       // 红色
            case "animal": return "#8B5CF6";        // 紫色
            case "community": return "#06B6D4";     // 青色
            default: return "#6B7280";              // 灰色
        }
    }
    
    /**
     * 获取所有活动类型选项（用于筛选器）
     */
    public static Map<String, String> getActivityTypeOptions() {
        Map<String, String> options = new LinkedHashMap<>();
        options.put("all", "全部");
        options.put("environmental", "环保");
        options.put("education", "教育");
        options.put("elderly", "助老");
        options.put("medical", "医疗");
        options.put("animal", "动物保护");
        options.put("community", "社区服务");
        options.put("emergency", "应急服务");
        options.put("cultural", "文化传播");
        return options;
    }
}