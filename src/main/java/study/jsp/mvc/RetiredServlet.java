package study.jsp.mvc;

import java.io.IOException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/mvc/retired")
public class RetiredServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        if ("plain".equals(request.getParameter("reply"))) {
            response.setStatus(HttpServletResponse.SC_GONE);
            response.setContentType("text/plain; charset=UTF-8");
            response.getWriter().print("归档入口已停用（Servlet 直接响应）");
            return;
        }
        response.sendError(HttpServletResponse.SC_GONE);
    }
}
