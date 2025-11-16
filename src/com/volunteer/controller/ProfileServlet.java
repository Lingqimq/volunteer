package com.volunteer.controller;

import com.volunteer.dao.*;
import com.volunteer.model.Volunteer;
import com.volunteer.model.ServiceRecord;
import com.volunteer.model.Badge;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {
    private VolunteerDAO volunteerDAO;
    private ServiceHoursDAO serviceHoursDAO;
    private SkillDAO skillDAO;
    private BadgeDAO badgeDAO;
    
    @Override
    public void init() throws ServletException {
        volunteerDAO = new VolunteerDAO();
        serviceHoursDAO = new ServiceHoursDAO();
        skillDAO = new SkillDAO();
        badgeDAO = new BadgeDAO();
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
        int volunteerId = volunteer.getId();
        
        try {
            // 获取志愿者详细信息
            Volunteer detailedVolunteer = volunteerDAO.getVolunteerById(volunteerId);
            
            // 获取服务记录
            List<ServiceRecord> serviceRecords = serviceHoursDAO.getServiceRecordsByVolunteer(volunteerId);
            
            // 获取技能列表
            List<String> skills = skillDAO.getSkillsByVolunteer(volunteerId);
            
            // 获取成就徽章
            List<Badge> badges = badgeDAO.getBadgesByVolunteer(volunteerId);
            
            // 计算统计数据
            double totalServiceHours = serviceHoursDAO.getTotalServiceHours(volunteerId);
            int activityCount = serviceHoursDAO.getActivityCount(volunteerId);
            String volunteerLevel = calculateVolunteerLevel(totalServiceHours);
            
            // 设置请求属性
            request.setAttribute("volunteer", detailedVolunteer);
            request.setAttribute("serviceRecords", serviceRecords);
            request.setAttribute("skills", skills);
            request.setAttribute("badges", badges);
            request.setAttribute("totalServiceHours", totalServiceHours);
            request.setAttribute("activityCount", activityCount);
            request.setAttribute("volunteerLevel", volunteerLevel);
            
            // 转发到个人资料页面
            request.getRequestDispatcher("/profile.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "加载个人资料失败: " + e.getMessage());
            request.getRequestDispatcher("/profile.jsp").forward(request, response);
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
        int volunteerId = volunteer.getId();
        
        String action = request.getParameter("action");
        
        try {
            if ("updateProfile".equals(action)) {
                // 更新基本信息
                updateBasicInfo(request, volunteerId);
                session.setAttribute("successMessage", "个人信息更新成功！");
            } else if ("updateSkills".equals(action)) {
                // 更新技能
                updateSkills(request, volunteerId);
                session.setAttribute("successMessage", "技能信息更新成功！");
            }
            
            response.sendRedirect(request.getContextPath() + "/profile");
            
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "操作失败: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/profile");
        }
    }
    
    private void updateBasicInfo(HttpServletRequest request, int volunteerId) {
        String realName = request.getParameter("realName");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        
        volunteerDAO.updateVolunteerInfo(volunteerId, realName, phone, email);
    }
    
    private void updateSkills(HttpServletRequest request, int volunteerId) {
        String[] skills = request.getParameterValues("skills");
        skillDAO.updateVolunteerSkills(volunteerId, skills);
    }
    
    private String calculateVolunteerLevel(double totalHours) {
        if (totalHours >= 500) return "五星志愿者";
        else if (totalHours >= 200) return "四星志愿者";
        else if (totalHours >= 100) return "三星志愿者";
        else if (totalHours >= 50) return "二星志愿者";
        else if (totalHours >= 10) return "一星志愿者";
        else return "新星志愿者";
    }
}