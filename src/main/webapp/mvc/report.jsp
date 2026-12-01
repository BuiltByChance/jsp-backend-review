<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" session="false" errorPage="/WEB-INF/mvc/report-error.jsp" %>
<%-- 受控的固定异常，仅用于观察当前 JSP 的 errorPage。 --%>
<%
    if ("demo".equals(request.getParameter("mode"))) {
        throw new IllegalStateException("demo-report-details");
    }
%>
<!doctype html>
<html lang="zh-CN">
<head><meta charset="UTF-8"><title>交接报表</title></head>
<body><h1>交接报表已就绪</h1></body>
</html>
