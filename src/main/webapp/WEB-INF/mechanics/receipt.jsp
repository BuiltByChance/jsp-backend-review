<%@ page pageEncoding="UTF-8" contentType="text/plain; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
target=receipt
ticket=${requestScope.ticket}
channel=<c:out value="${param.channel}"/>
