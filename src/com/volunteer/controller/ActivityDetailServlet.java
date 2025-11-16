// ActivityDetailServlet.java
package com.volunteer.controller;

import com.volunteer.dao.ActivityDAO;
import com.volunteer.model.Activity;
import javax.servlet.*;
import javax.servlet.annotation.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/activity-detail")
public class ActivityDetailServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
        	// 在ActivityDetailServlet的doGet方法中添加
        	List<Activity> recentActivities = ActivityDAO.getRecentActivitiesStatic(5); // 获取最近5个活动
        	request.setAttribute("recentActivities", recentActivities);
        	
            int activityId = Integer.parseInt(request.getParameter("id"));
            ActivityDAO activityDAO = new ActivityDAO();
            Activity activity = activityDAO.getActivityById(activityId);
            
            if (activity != null) {
                request.setAttribute("activity", activity);
                RequestDispatcher dispatcher = request.getRequestDispatcher("/activity-detail.jsp");
                dispatcher.forward(request, response);
            } else {
                // 活动不存在
                response.sendRedirect(request.getContextPath() + "/activities?error=活动不存在");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/activities?error=参数错误");
        }
    }
}