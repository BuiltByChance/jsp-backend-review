<%@ page pageEncoding="UTF-8" contentType="text/plain; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="ticket" scope="request" value="R-17"/>
caller-buffer-before-forward
<jsp:forward page="/WEB-INF/mechanics/receipt.jsp">
    <jsp:param name="channel" value="forward"/>
</jsp:forward>
caller-text-after-forward
