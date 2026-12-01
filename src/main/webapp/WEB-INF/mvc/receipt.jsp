<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" session="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!doctype html>
<html lang="zh-CN">
<head><meta charset="UTF-8"><title>交接回执</title></head>
<body>
<h1>交接回执</h1>
<dl>
  <dt>回执请求使用的方法</dt><dd>${pageContext.request.method}</dd>
  <dt>上一次 POST 的 request 草稿</dt><dd><c:out value="${requestScope.draft}" default="已结束"/></dd>
  <dt>当前会话最近保存的备注</dt><dd><c:out value="${requestScope.savedNote}" default="尚未保存"/></dd>
</dl>
<a href="note">返回表单</a>
</body>
</html>
