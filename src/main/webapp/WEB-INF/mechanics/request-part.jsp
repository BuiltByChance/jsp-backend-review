<%@ page pageEncoding="UTF-8" contentType="text/plain; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
dynamicPageEmpty=${empty pageScope.marker}
dynamicTicket=${requestScope.ticket}
dynamicChannel=<c:out value="${param.channel}"/>
