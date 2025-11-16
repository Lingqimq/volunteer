package com.volunteer.controller;

import com.volunteer.dao.ServiceHoursDAO;
import com.volunteer.model.ServiceRecord;
import com.volunteer.model.Volunteer;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/service-record")
public class ServiceRecordServlet extends HttpServlet {
    private ServiceHoursDAO serviceHoursDAO;
    
    @Override
    public void init() throws ServletException {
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
            // 获取查询参数
            String yearFilter = request.getParameter("year");
            String monthFilter = request.getParameter("month");
            String typeFilter = request.getParameter("type");
            
            // 获取服务记录
            List<ServiceRecord> serviceRecords = serviceHoursDAO.getServiceRecordsByVolunteer(volunteerId, yearFilter, monthFilter, typeFilter);
            
            // 计算统计数据
            double totalServiceHours = serviceHoursDAO.getTotalServiceHours(volunteerId);
            double monthlyServiceHours = serviceHoursDAO.getMonthlyServiceHours(volunteerId);
            int activityCount = serviceHoursDAO.getActivityCount(volunteerId);
            
            // 获取年度统计
            List<Object[]> yearlyStats = serviceHoursDAO.getYearlyServiceStats(volunteerId);
            
            // 获取活动类型分布
            List<Object[]> typeDistribution = serviceHoursDAO.getServiceTypeDistribution(volunteerId);
            
            // 设置请求属性
            request.setAttribute("serviceRecords", serviceRecords);
            request.setAttribute("totalServiceHours", totalServiceHours);
            request.setAttribute("monthlyServiceHours", monthlyServiceHours);
            request.setAttribute("activityCount", activityCount);
            request.setAttribute("yearlyStats", yearlyStats);
            request.setAttribute("typeDistribution", typeDistribution);
            request.setAttribute("yearFilter", yearFilter);
            request.setAttribute("monthFilter", monthFilter);
            request.setAttribute("typeFilter", typeFilter);
            
            // 转发到服务记录页面
            request.getRequestDispatcher("/service-record.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "加载服务记录失败: " + e.getMessage());
            request.getRequestDispatcher("/service-record.jsp").forward(request, response);
        }
    }
}