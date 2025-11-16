package com.volunteer.controller;

import com.volunteer.dao.VolunteerDAO;
import com.volunteer.model.Volunteer;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private VolunteerDAO volunteerDAO;
    
    @Override
    public void init() throws ServletException {
        volunteerDAO = new VolunteerDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 显示注册页面
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String email = request.getParameter("email");
        String realName = request.getParameter("realName");
        String phone = request.getParameter("phone");
        
        // 基本验证
        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "两次输入的密码不一致");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }
        
        if (volunteerDAO.isUsernameExists(username)) {
            request.setAttribute("error", "用户名已存在");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }
        
        if (volunteerDAO.isEmailExists(email)) {
            request.setAttribute("error", "邮箱已被注册");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }
        
        // 创建志愿者对象
        Volunteer volunteer = new Volunteer(username, password, email, realName, phone);
        
        if (volunteerDAO.register(volunteer)) {
            // 注册成功，跳转到登录页面
            request.setAttribute("success", "注册成功，请登录");
            response.sendRedirect("login");
        } else {
            // 注册失败
            request.setAttribute("error", "注册失败，请重试");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }
}