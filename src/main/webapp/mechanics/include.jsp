<%@ page pageEncoding="UTF-8" contentType="text/plain; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<% String translationLabel = "same-unit"; %>
<c:set var="marker" value="caller-page"/>
<c:set var="ticket" scope="request" value="R-17"/>
<%@ include file="/WEB-INF/mechanics/translation.jspf" %>
<jsp:include page="/WEB-INF/mechanics/request-part.jsp">
    <jsp:param name="channel" value="component"/>
</jsp:include>
callerChannel=<c:out value="${param.channel}" default="absent"/>
callerPage=${pageScope.marker}
