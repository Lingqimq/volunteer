package com.volunteer.controller;

import com.volunteer.dao.VolunteerDAO;
import com.volunteer.model.Volunteer;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private VolunteerDAO volunteerDAO;
    
    @Override
    public void init() throws ServletException {
        volunteerDAO = new VolunteerDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 显示登录页面
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        
        Volunteer volunteer = volunteerDAO.findByUsername(username);
        
        if (volunteer != null && volunteer.getPassword().equals(password)) {
            // 登录成功
            volunteerDAO.updateLastLogin(volunteer.getId());
            
            // 将用户信息存入session
            HttpSession session = request.getSession();
            session.setAttribute("volunteer", volunteer);
            session.setAttribute("username", volunteer.getUsername());
            session.setAttribute("realName", volunteer.getRealName());
            
            // 重定向到仪表盘
            response.sendRedirect("dashboard");
        } else {
            // 登录失败
            request.setAttribute("error", "用户名或密码错误");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}