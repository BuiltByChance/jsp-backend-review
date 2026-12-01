<%@ page pageEncoding="UTF-8" contentType="text/plain; charset=UTF-8" session="false"
         errorPage="/WEB-INF/mechanics/error.jsp" %>
<% if ("on".equals(request.getParameter("fail"))) {
       throw new IllegalStateException("review exercise");
   }
%>
result=ok
