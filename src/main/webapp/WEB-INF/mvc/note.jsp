<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="zh-CN">
<head><meta charset="UTF-8"><title>交接备注</title></head>
<body>
<h1>交接备注</h1>
<form method="post" accept-charset="UTF-8">
  <label>备注 <textarea name="text" required><c:out value="${requestScope.draft}"/></textarea></label>
  <button name="action" value="preview">预览</button>
  <button name="action" value="save">保存</button>
</form>
<c:if test="${not empty requestScope.problem}"><p role="alert"><c:out value="${requestScope.problem}"/></p></c:if>
<c:if test="${not empty requestScope.draft}">
  <h2>预览</h2>
  <p id="preview"><c:out value="${requestScope.draft}"/></p>
</c:if>
<p>视图收到的分派类型为 <code>${pageContext.request.dispatcherType}</code>。</p>
</body>
</html>
