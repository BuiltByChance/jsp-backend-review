<%@ tag pageEncoding="UTF-8" body-content="scriptless" %>
<%@ attribute name="title" type="java.lang.String" required="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<section>
    <h2><c:out value="${title}"/></h2>
    <jsp:doBody/>
</section>
