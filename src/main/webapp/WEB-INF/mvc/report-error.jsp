<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" isErrorPage="true" session="false" %>
<!doctype html>
<html lang="zh-CN">
<head><meta charset="UTF-8"><title>报表暂不可用</title></head>
<body>
<h1>报表暂不可用</h1>
<p>状态 <code>${pageContext.errorData.statusCode}</code></p>
<p>异常已传入处理页 <code>${pageContext.errorData.throwable ne null}</code></p>
</body>
</html>
