package study.jsp.views;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@WebServlet({"/views/scope", "/views/el", "/views/tags"})
public class ViewLabServlet extends HttpServlet {
    private static final List<OrderLine> SAMPLE_LINES = List.of(
            new OrderLine("PEN", 2, new BigDecimal("25.00")),
            new OrderLine("BOOK", 1, new BigDecimal("8.00")));

    @Override
    public void init() {
        getServletContext().setAttribute("viewTier", "APPLICATION");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String template;
        switch (request.getServletPath()) {
            case "/views/scope" -> {
                if ("yes".equals(request.getParameter("remember"))) {
                    request.getSession().setAttribute("viewTier", "SESSION");
                }
                if (!"yes".equals(request.getParameter("skipRequest"))) {
                    request.setAttribute("viewTier", "REQUEST");
                }
                template = "scope";
            }
            case "/views/el" -> {
                request.setAttribute("sku", "MODEL-PEN");
                request.setAttribute("lines", SAMPLE_LINES);
                request.setAttribute("rules", Map.of("min-qty", "3"));
                template = "el";
            }
            case "/views/tags" -> {
                List<OrderLine> lines = "yes".equals(request.getParameter("empty"))
                        ? List.of() : SAMPLE_LINES;
                request.setAttribute("lines", lines);
                template = "tags";
            }
            default -> {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
        }
        request.getRequestDispatcher("/WEB-INF/views-lab/" + template + ".jsp")
                .forward(request, response);
    }
}
