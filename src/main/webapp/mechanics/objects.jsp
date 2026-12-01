<%@ page pageEncoding="UTF-8" contentType="text/plain; charset=UTF-8" %>
<% pageContext.setAttribute("ticket", "page-only"); %>
method=<%= request.getMethod() %>
encoding=<%= response.getCharacterEncoding() %>
pageAttribute=<%= pageContext.getAttribute("ticket") %>
sessionAttached=<%= session == request.getSession(false) %>
configOwnsApplication=<%= config.getServletContext() == application %>
pageIsThis=<%= page == this %>
<% out.println("writer=JspWriter"); %>
