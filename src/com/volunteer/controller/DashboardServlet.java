package com.volunteer.controller;

import com.volunteer.dao.ActivityDAO;
import com.volunteer.dao.ServiceHoursDAO;
import com.volunteer.dao.VolunteerDAO;
import com.volunteer.model.Activity;
import com.volunteer.model.Volunteer;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {
    private VolunteerDAO volunteerDAO;
    private ActivityDAO activityDAO;
    private ServiceHoursDAO serviceHoursDAO;
    
    @Override
    public void init() throws ServletException {
        volunteerDAO = new VolunteerDAO();
        activityDAO = new ActivityDAO();
        serviceHoursDAO = new ServiceHoursDAO();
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
            // 获取仪表盘数据
            double monthlyHours = serviceHoursDAO.getMonthlyServiceHours(volunteerId);
            int activityCount = volunteerDAO.getParticipatedActivitiesCount(volunteerId);
            int upcomingCount = activityDAO.getUpcomingActivitiesCount(volunteerId);
            List<Activity> registeredActivities = activityDAO.getRegisteredActivities(volunteerId);
            
            // 设置请求属性
            request.setAttribute("monthlyHours", monthlyHours);
            request.setAttribute("activityCount", activityCount);
            request.setAttribute("upcomingCount", upcomingCount);
            request.setAttribute("registeredActivities", registeredActivities);
            
            // 转发到仪表盘页面
            request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "获取仪表盘数据失败: " + e.getMessage());
            request.getRequestDispatcher("/dashboard.jsp").forward(request, response);
        }
    }
}