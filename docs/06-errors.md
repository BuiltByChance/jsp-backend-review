# 06 · 看懂错误响应，正确输出用户文本

排查 JSP 页面时，先看 HTTP 状态和响应正文，再看由哪个组件生成正文。一个返回 410 的 Servlet 可以自己写文本，也可以交给容器选错误页。这个区别会决定错误页能读到哪些信息。

下列命令使用 [README](../README.md) 的默认部署地址。Windows PowerShell 请使用 `curl.exe`。

## 同一个 410，两个响应来源

本例的归档入口已经停用。在默认分支中，控制器调用 `response.sendError(410)`，`web.xml` 把 410 映射到 `/WEB-INF/mvc/gone.jsp`。容器进行错误分派，填入 `jakarta.servlet.error.status_code` 等请求属性。JSP 声明 `isErrorPage="true"` 后，可通过 `pageContext.errorData.statusCode` 读到 410。[Servlet 6.0 §10.9](https://jakarta.ee/specifications/servlet/6.0/jakarta-servlet-spec-6.0#_Error_Handling) · [分派配置](../src/main/webapp/WEB-INF/web.xml) · [错误页](../src/main/webapp/WEB-INF/mvc/gone.jsp)

```sh
curl -i http://localhost:8080/jsp-review/mvc/retired
curl -i "http://localhost:8080/jsp-review/mvc/retired?reply=plain"
```

| 观察点 | 第一条请求 | 第二条请求 |
| --- | --- | --- |
| 状态码 | 410 | 410 |
| 响应类型 | `text/html` | `text/plain` |
| 正文证据 | “归档入口已停用”、`<code>410</code>` 和 `<code>ERROR</code>` | “归档入口已停用（Servlet 直接响应）” |

第二条进入控制器的 `setStatus(410)` 分支，接着由控制器写入正文。若线上监控记录了正确的状态码，浏览器却没显示预期的自定义错误页，先检查代码走的是哪个分支。[归档控制器](../src/main/java/study/jsp/mvc/RetiredServlet.java)

## 当前 JSP 出异常时移交给谁

交接报表用 `<%@ page errorPage="/WEB-INF/mvc/report-error.jsp" %>` 声明本页的异常处理目标。请求参数 `mode=demo` 只用于触发代码中预设的固定异常。异常在生成报表正文前发生，容器可以将请求移交给处理页。处理页用 `isErrorPage="true"` 启用错误上下文，读取状态码并判断 `errorData.throwable` 是否存在。[Pages 3.1 §1.4.2–1.4.3](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#request-time-processing-errors) · [报表入口](../src/main/webapp/mvc/report.jsp) · [报表错误页](../src/main/webapp/WEB-INF/mvc/report-error.jsp)

```sh
curl -i http://localhost:8080/jsp-review/mvc/report.jsp
curl -i "http://localhost:8080/jsp-review/mvc/report.jsp?mode=demo"
```

第一条返回 `200` 和“交接报表已就绪”。第二条返回 `500` 和“报表暂不可用”，以及 `<code>true</code>`。后者说明处理页已取得异常对象。对照源码，异常消息为 `demo-report-details`，响应正文只展示对读者有意义的提示和用于实验的状态值。排查实际故障时，堆栈和内部异常消息应留给服务端日志。

## 把备注作为 HTML 文本显示

用户输入的交接备注可能带有尖括号和连接符。控制器保留原字符串，JSP 在写入 HTML 文本节点时使用 `<c:out value="${requestScope.draft}"/>`。这个标签的 `escapeXml` 默认是 `true`，会转义 `<`、`>`、`&` 等字符。普通的 `${...}` 只求值，直接插进模板文本时不会自动做 HTML 转义。这里的规则适用于示例中的 HTML 文本位置。嵌入 JavaScript 或拼接 URL 时，必须按各自的语法处理。[Jakarta Tags 3.0 · c:out](https://jakarta.ee/specifications/tags/3.0/tagdocs/c/out) · [预览视图](../src/main/webapp/WEB-INF/mvc/note.jsp)

```sh
curl -i -d "action=preview&text=%E5%80%BC%E7%8F%AD%3CA%3E%26B" http://localhost:8080/jsp-review/mvc/note
```

提交值是 `值班<A>&B`。原始响应中的预览段落应为：

```html
<p id="preview">值班&lt;A&gt;&amp;B</p>
```

在浏览器表单里输入同样的备注并点击“预览”，页面上能看到完整的 `值班<A>&B`。对照原始响应与页面即可验证两个设置。UTF-8 让汉字按原样解码，输出转义让浏览器把尖括号当作备注字符。把实体字符串存回会话会让下次渲染再次转义，所以本例始终保存原值。

**复习题**　排障时只看最终状态码，能区分 `sendError(410)` 与 `setStatus(410)` 吗？

**核对**　两条命令都返回 410。对照响应类型、正文及错误页中的 `dispatcherType`，才能确认容器是否执行了错误分派。

[上一章 · MVC 与会话](05-mvc.md) · [回目录](../README.md)
