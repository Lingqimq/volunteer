package com.volunteer.model;

import java.util.Date;

public class Badge {
    private int id;
    private String name;
    private String description;
    private String icon;
    private String category;
    private String rarity; // common, rare, epic, legendary
    private Date earnedDate;
    private boolean earned;
    private String unlockCondition;
    
    // 构造方法
    public Badge() {}
    
    // Getter和Setter方法
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    
    public String getIcon() { return icon; }
    public void setIcon(String icon) { this.icon = icon; }
    
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    
    public String getRarity() { return rarity; }
    public void setRarity(String rarity) { this.rarity = rarity; }
    
    public Date getEarnedDate() { return earnedDate; }
    public void setEarnedDate(Date earnedDate) { this.earnedDate = earnedDate; }
    
    public boolean isEarned() { return earned; }
    public void setEarned(boolean earned) { this.earned = earned; }
    
    public String getUnlockCondition() { return unlockCondition; }
    public void setUnlockCondition(String unlockCondition) { this.unlockCondition = unlockCondition; }
}