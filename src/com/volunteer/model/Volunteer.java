package com.volunteer.model;

import java.util.Date;

public class Volunteer {
    private int id;
    private String username;
    private String password;
    private String email;
    private String realName;
    private String phone;
    private Date registerTime;
    private Date lastLogin;
    private String status;
    
    // 构造方法
    public Volunteer() {}
    
    public Volunteer(String username, String password, String email, String realName, String phone) {
        this.username = username;
        this.password = password;
        this.email = email;
        this.realName = realName;
        this.phone = phone;
    }
    
    // Getter和Setter方法
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    
    public String getRealName() { return realName; }
    public void setRealName(String realName) { this.realName = realName; }
    
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    
    public Date getRegisterTime() { return registerTime; }
    public void setRegisterTime(Date registerTime) { this.registerTime = registerTime; }
    
    public Date getLastLogin() { return lastLogin; }
    public void setLastLogin(Date lastLogin) { this.lastLogin = lastLogin; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}