package com.volunteer.controller;

import com.volunteer.dao.ActivityRegistrationDAO;
import com.volunteer.model.Volunteer;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet("/register-activity")
public class ActivityRegistrationServlet extends HttpServlet {
    private ActivityRegistrationDAO registrationDAO;
    
    @Override
    public void init() throws ServletException {
        registrationDAO = new ActivityRegistrationDAO();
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
        int activityId = Integer.parseInt(request.getParameter("activityId"));
        
        try {
            boolean success = registrationDAO.registerForActivity(volunteerId, activityId);
            
            if (success) {
                session.setAttribute("successMessage", "报名成功！");
            } else {
                session.setAttribute("errorMessage", "报名失败，请重试或联系管理员。");
            }
            
            response.sendRedirect(request.getContextPath() + "/activities");
            
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("errorMessage", "报名过程中出现错误: " + e.getMessage());
            response.sendRedirect(request.getContextPath() + "/activities");
        }
    }
}