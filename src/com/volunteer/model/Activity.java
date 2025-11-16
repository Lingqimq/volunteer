package com.volunteer.model;

import java.util.Date;

public class Activity {
    private int id;
    private String title;
    private String description;
    private Date startTime;
    private Date endTime;
    private String location;
    private int requiredVolunteers;
    private int currentVolunteers;
    private String status; // pending, active, completed, cancelled
    private String type;   // environmental, education, elderly, medical, animal, community
    private Date createdTime;
    private int createdBy;
    private double duration;
    
    // 默认构造方法
    public Activity() {}
    
    // 用于创建新活动的构造方法
    public Activity(String title, String description, Date startTime, 
    		Date endTime, String location, int requiredVolunteers, 
    		String type, int createdBy, double duration) {
        this.title = title;
        this.description = description;
        this.startTime = startTime;
        this.endTime = endTime;
        this.location = location;
        this.requiredVolunteers = requiredVolunteers;
        this.type = type;
        this.createdBy = createdBy;
        this.status = "pending";
        this.currentVolunteers = 0;
        this.createdTime = new Date();
        this.duration = duration;
    }
    
    // Getter 和 Setter 方法
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public Date getStartTime() { return startTime; }
    public void setStartTime(Date startTime) { this.startTime = startTime; }
    
    public Date getEndTime() { return endTime; }
    public void setEndTime(Date endTime) { this.endTime = endTime; }
    
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
    
    public int getRequiredVolunteers() { return requiredVolunteers; }
    public void setRequiredVolunteers(int requiredVolunteers) { this.requiredVolunteers = requiredVolunteers; }
    
    public int getCurrentVolunteers() { return currentVolunteers; }
    public void setCurrentVolunteers(int currentVolunteers) { this.currentVolunteers = currentVolunteers; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public String getType() { return type; }
    public void setType(String type) { this.type = type; }
    
    public Date getCreatedTime() { return createdTime; }
    public void setCreatedTime(Date createdTime) { this.createdTime = createdTime; }
    
    public int getCreatedBy() { return createdBy; }
    public void setCreatedBy(int createdBy) { this.createdBy = createdBy; }
    
    /**
     * 获取剩余名额
     */
    public int getRemainingSlots() {
        return Math.max(0, requiredVolunteers - currentVolunteers);
    }
    
    /**
     * 检查活动是否可报名
     */
    public boolean isAvailableForRegistration() {
        return "pending".equals(status) && getRemainingSlots() > 0 && startTime.after(new Date());
    }
    
    /**
     * 获取报名进度百分比
     */
    public double getRegistrationProgress() {
        if (requiredVolunteers == 0) return 0;
        return (double) currentVolunteers / requiredVolunteers * 100;
    }
    
    
    public double getDuration() { 
        // 如果duration没有设置，根据开始和结束时间计算
        if (duration == 0 && startTime != null && endTime != null) {
            long diff = endTime.getTime() - startTime.getTime();
            return (double) diff / (1000 * 60 * 60); // 转换为小时
        }
        return duration; 
    }
    
    public void setDuration(double duration) { this.duration = duration; }
    
    // 计算持续时间的便捷方法
    public double calculateDuration() {
        if (startTime != null && endTime != null) {
            long diff = endTime.getTime() - startTime.getTime();
            return (double) diff / (1000 * 60 * 60); // 转换为小时
        }
        return 0;
    }
}