<%@ page pageEncoding="UTF-8" contentType="text/plain; charset=UTF-8" session="false" %>
<jsp:useBean id="line" scope="request" class="study.jsp.mechanics.OrderLine">
    <jsp:setProperty name="line" property="quantity" value="99"/>
</jsp:useBean>
reusedQuantity=<jsp:getProperty name="line" property="quantity"/>
