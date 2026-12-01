<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="zh-CN">
<head><meta charset="utf-8"><title>读取订单模型</title></head>
<body>
<h1>从请求到订单模型</h1>
<ul>
    <li>method=<c:out value="${pageContext.request.method}"/></li>
    <li>query=<c:out value="${param.sku}" default="(unset)"/></li>
    <li>all=<c:forEach items="${paramValues.sku}" var="item" varStatus="s"><c:if test="${not s.first}">,</c:if><c:out value="${item}"/></c:forEach></li>
    <li>model=${requestScope.sku}</li>
    <li>firstSku=${lines[0].sku}</li>
    <li>secondQty=${lines[1]['quantity']}</li>
    <li>minQty=${rules['min-qty']}</li>
    <li>nextQty=${rules['min-qty'] + 1}</li>
    <li>linesEmpty=${empty lines}</li>
    <li>filterEmpty=${empty param.filter}</li>
</ul>
</body></html>
