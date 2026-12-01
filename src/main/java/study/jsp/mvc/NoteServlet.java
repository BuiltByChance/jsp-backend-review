package study.jsp.mvc;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/mvc/note")
public class NoteServlet extends HttpServlet {
    private static final String FORM = "/WEB-INF/mvc/note.jsp";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher(FORM).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding(StandardCharsets.UTF_8.name());
        String input = request.getParameter("text");
        String note = input == null ? "" : input.strip();
        String action = request.getParameter("action");
        if (note.isEmpty() || note.codePointCount(0, note.length()) > 80) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            request.setAttribute("problem", "备注须为 1 至 80 个字符");
            request.getRequestDispatcher(FORM).forward(request, response);
            return;
        }

        request.setAttribute("draft", note);
        if ("preview".equals(action)) {
            request.getRequestDispatcher(FORM).forward(request, response);
            return;
        }
        if (!"save".equals(action)) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        request.getSession().setAttribute("lastNote", note);
        response.setStatus(HttpServletResponse.SC_SEE_OTHER);
        response.setHeader("Location", request.getContextPath() + "/mvc/receipt");
    }
}
