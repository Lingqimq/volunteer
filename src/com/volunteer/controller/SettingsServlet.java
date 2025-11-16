package com.volunteer.controller;

import com.volunteer.dao.VolunteerDAO;
import com.volunteer.model.Volunteer;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/settings")
public class SettingsServlet extends HttpServlet {
    private VolunteerDAO volunteerDAO;
    
    @Override
    public void init() throws ServletException {
        volunteerDAO = new VolunteerDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 检查用户是否登录
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("volunteer") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        Volunteer volunteer = (Volunteer) session.getAttribute("volunteer");
        
        try {
            // 获取志愿者详细信息
            Volunteer detailedVolunteer = volunteerDAO.getVolunteerById(volunteer.getId());
            request.setAttribute("volunteer", detailedVolunteer);
            
            // 获取用户设置（这里可以从数据库获取，暂时使用默认值）
            Map<String, String> userSettings = getUserSettings(volunteer.getId());
            request.setAttribute("userSettings", userSettings);
            
            // 转发到设置页面
            request.getRequestDispatcher("/settings.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "加载设置失败: " + e.getMessage());
            request.getRequestDispatcher("/settings.jsp").forward(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 检查用户是否登录
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("volunteer") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        Volunteer volunteer = (Volunteer) session.getAttribute("volunteer");
        String action = request.getParameter("action");
        
        try {
            if ("updatePassword".equals(action)) {
                updatePassword(request, volunteer.getId());
                session.setAttribute("successMessage", "密码修改成功！");
            } else if ("updateSettings".equals(action)) {
                updateUserSettings(request, volunteer.getId());
                session.setAttribute("successMessage", "设置更新成功！");
            } else if ("updateNotification".equals(action)) {
                updateNotificationSettings(request, volunteer.getId());
                session.setAttribute("successMessage", "通知设置更新成功！");
            }
            
            response.sendRedirect(request.getContextPath() + "/settings");
            
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "操作失败: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/settings");
        }
    }
    
    private void updatePassword(HttpServletRequest request, int volunteerId) {
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        // 验证当前密码
        Volunteer volunteer = volunteerDAO.getVolunteerById(volunteerId);
        if (!volunteer.getPassword().equals(currentPassword)) {
            throw new RuntimeException("当前密码不正确");
        }
        
        // 验证新密码和确认密码是否一致
        if (!newPassword.equals(confirmPassword)) {
            throw new RuntimeException("新密码和确认密码不一致");
        }
        
        // 更新密码
        volunteerDAO.updatePassword(volunteerId, newPassword);
    }
    
    private void updateUserSettings(HttpServletRequest request, int volunteerId) {
        // 这里可以更新用户的其他设置
        // 例如：时区、语言、主题等
    }
    
    private void updateNotificationSettings(HttpServletRequest request, int volunteerId) {
        // 这里可以更新通知设置
        // 例如：邮件通知、短信通知等
    }
    
    private Map<String, String> getUserSettings(int volunteerId) {
        // 从数据库获取用户设置，这里使用默认值
        Map<String, String> settings = new HashMap<>();
        settings.put("theme", "light");
        settings.put("language", "zh-CN");
        settings.put("timezone", "Asia/Shanghai");
        settings.put("emailNotifications", "true");
        settings.put("smsNotifications", "false");
        settings.put("activityReminders", "true");
        settings.put("newsletter", "true");
        return settings;
    }
}