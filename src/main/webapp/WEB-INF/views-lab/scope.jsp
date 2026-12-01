<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="zh-CN">
<head><meta charset="utf-8"><title>四个作用域</title></head>
<body>
<h1>谁提供了当前的 viewTier？</h1>
<c:set var="viewTier" value="PAGE" scope="page"/>
<ul>
    <li>lookup=${viewTier}</li>
    <li>page=${pageScope.viewTier}</li>
    <li>request=<c:out value="${requestScope.viewTier}" default="(unset)"/></li>
    <li>session=<c:out value="${sessionScope.viewTier}" default="(unset)"/></li>
    <li>application=${applicationScope.viewTier}</li>
</ul>
<jsp:include page="/WEB-INF/views-lab/included-scope.jsp"/>
</body></html>
