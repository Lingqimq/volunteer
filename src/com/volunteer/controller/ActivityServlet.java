package com.volunteer.controller;

import com.volunteer.dao.ActivityDAO;
import com.volunteer.model.Activity;
import com.volunteer.model.Volunteer;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/activities")
public class ActivityServlet extends HttpServlet {
    private ActivityDAO activityDAO;
    
    @Override
    public void init() throws ServletException {
        activityDAO = new ActivityDAO();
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
            // 获取查询参数
            String keyword = request.getParameter("keyword");
            String dateFilter = request.getParameter("dateFilter");
            String typeFilter = request.getParameter("typeFilter");
            String locationFilter = request.getParameter("locationFilter");
            
            // 获取活动列表
            List<Activity> activities = activityDAO.getActivitiesByFilters(keyword, dateFilter, typeFilter, locationFilter);
            
            // 预加载用户的报名状态
            Map<Integer, Boolean> registrationStatus = new HashMap<>();
            for (Activity activity : activities) {
                boolean isRegistered = activityDAO.isVolunteerRegistered(volunteer.getId(), activity.getId());
                registrationStatus.put(activity.getId(), isRegistered);
            }
            
            // 设置请求属性
            request.setAttribute("activities", activities);
            request.setAttribute("registrationStatus", registrationStatus);
            request.setAttribute("keyword", keyword);
            request.setAttribute("dateFilter", dateFilter);
            request.setAttribute("typeFilter", typeFilter);
            request.setAttribute("locationFilter", locationFilter);
            
            // 转发到活动页面
            request.getRequestDispatcher("/activities.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "获取活动列表失败: " + e.getMessage());
            request.getRequestDispatcher("/activities.jsp").forward(request, response);
        }
    }
}