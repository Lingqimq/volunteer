<%@ page import="com.volunteer.model.Volunteer" %>
<%
	// 检查session
	HttpSession userSession = request.getSession(false);
	if (userSession == null || userSession.getAttribute("volunteer") == null) {
	    response.sendRedirect(request.getContextPath() + "/login");
	    return;
	}

    Volunteer volunteer = (Volunteer) session.getAttribute("volunteer");
    String realName = (String) session.getAttribute("realName");
    String username = (String) session.getAttribute("username");
%>

<script>
// 通用的页面跳转函数
function navigateTo(url) {
    console.log('跳转到:', url);
    window.location.href = url;
}

// 设置当前页面导航项激活状态
function setActiveNavItem() {
    const currentPath = window.location.pathname;
    const contextPath = '<%= request.getContextPath() %>';
    
    console.log('当前路径:', currentPath);
    console.log('上下文路径:', contextPath);
    
    // 移除所有active类
    document.querySelectorAll('.nav-item').forEach(item => {
        item.classList.remove('active');
    });
    
    // 根据当前路径设置激活状态
    document.querySelectorAll('.nav-item').forEach(item => {
        const onclickAttr = item.getAttribute('onclick');
        if (onclickAttr && onclickAttr.includes('navigateTo')) {
            const targetUrl = onclickAttr.match(/navigateTo\('([^']+)'\)/)[1];
            console.log('检查导航项:', targetUrl);
            
            if (currentPath === targetUrl || 
                currentPath === contextPath + targetUrl ||
                currentPath.endsWith(targetUrl)) {
                item.classList.add('active');
                console.log('设置激活状态:', targetUrl);
            }
        }
    });
}

// 页面加载完成后初始化导航状态
document.addEventListener('DOMContentLoaded', function() {
    setActiveNavItem();
    
    // 为导航项添加点击事件（增强交互）
    document.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', function() {
            // 视觉反馈：短暂改变背景色
            this.style.backgroundColor = 'rgba(255, 255, 255, 0.2)';
            setTimeout(() => {
                this.style.backgroundColor = '';
            }, 150);
        });
    });
});
</script>