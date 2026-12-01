<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="order" tagdir="/WEB-INF/tags/views" %>
<!doctype html>
<html lang="zh-CN">
<head><meta charset="utf-8"><title>订单摘要</title></head>
<body>
<h1>订单预览</h1>
<fmt:setLocale value="en_US" scope="page"/>
<c:set var="lineCount" value="${fn:length(requestScope.lines)}"/>
<order:panel title="订单明细">
    <p>行数=${lineCount}</p>
    <c:choose>
        <c:when test="${empty lines}"><p>暂无订单行</p></c:when>
        <c:otherwise>
            <ol>
                <c:forEach items="${lines}" var="line" varStatus="s">
                    <li>#${s.count} <c:out value="${line.sku}"/> × ${line.quantity} = <fmt:formatNumber value="${line.lineTotal}" pattern="0.00"/></li>
                </c:forEach>
            </ol>
        </c:otherwise>
    </c:choose>
    <c:if test="${lineCount gt 1}"><p>请核对多行商品</p></c:if>
</order:panel>
<order:panel title="订单备注">
    <p>备注=<c:out value="${param.note}" default="（未提供）"/></p>
</order:panel>
<c:url value="/views/el" var="detailUrl">
    <c:param name="sku" value="PEN"/>
    <c:param name="filter" value="${param.note}"/>
</c:url>
<p><a href="<c:out value='${detailUrl}'/>">查看筛选参数</a></p>
</body></html>
