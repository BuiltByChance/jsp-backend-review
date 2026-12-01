# 04 · 用标准标签与自定义标签渲染订单

给定控制器已经算好的订单行，模板只需决定显示什么、怎样排列、如何格式化。实验中的每行含 SKU、数量和金额。两行固定数据可切换为空列表。依次查看 [Servlet 准备的数据](../src/main/java/study/jsp/views/ViewLabServlet.java)、[订单页](../src/main/webapp/WEB-INF/views-lab/tags.jsp) 和 [可复用的 panel.tag](../src/main/webapp/WEB-INF/tags/views/panel.tag)。

## 实验一　循环、分支与数字格式

按 [README](../README.md) 启动后执行以下两条命令。Windows PowerShell 5.1 使用 `curl.exe`。

```sh
curl -sS "http://localhost:8080/jsp-review/views/tags?note=A%26B"
curl -sS "http://localhost:8080/jsp-review/views/tags?empty=yes"
```

第一条请求的明细区出现 `行数=2`、`#1 PEN × 2 = 25.00`、`#2 BOOK × 1 = 8.00` 和 `请核对多行商品`。第二条请求出现 `行数=0`、`暂无订单行`，两条明细和多行提示都会消失。沿着下面的步骤可以逐行解释差异。

| 页面中的操作 | 观察点 |
| --- | --- |
| `<c:set var="lineCount" value="${fn:length(requestScope.lines)}"/>` | `fn:length` 返回列表长度，`c:set` 把结果存在默认的 page 作用域。两次响应分别输出 2 和 0。 |
| `c:choose`、`c:when test="${empty lines}"`、`c:otherwise` | 一组互斥分支。空列表命中 `when`，有行时走 `otherwise`。 |
| `<c:forEach items="${lines}" var="line" varStatus="s">` | `line` 是本轮的订单行。`s.count` 从 1 开始显示行号，`s.index` 在本例中从 0 开始。 |
| `<c:if test="${lineCount gt 1}">` | 独立的显示条件。`gt` 表示“大于”，两行时额外显示核对提示。 |
| `<fmt:formatNumber value="${line.lineTotal}" pattern="0.00"/>` | 固定两位小数。金额由 Java 的 `BigDecimal` 提供，页面只负责展示。`fmt:setLocale` 固定为 `en_US`，以便复现小数点。 |

JSP 的 `taglib` 指令把页内前缀绑定到指定标签库。样例使用 Tags 3.0 的 `jakarta.tags.core`、`jakarta.tags.fmt` 和 `jakarta.tags.functions`。URI 用于定位标签库，项目通过 Maven 把 Tags API 和实现放进 WAR，容器翻译 JSP 时才能发现它们。[Tags 3.0](https://jakarta.ee/specifications/tags/3.0/) · [core 标签目录](https://jakarta.ee/specifications/tags/3.0/tagdocs/c/tld-summary.html) · [fmt 标签目录](https://jakarta.ee/specifications/tags/3.0/tagdocs/fmt/tld-summary.html) · [fn:length](https://jakarta.ee/specifications/tags/3.0/tagdocs/fn/length.fn.html)

## 实验二　同一段备注写进正文与 URL

再次查看第一条请求的原始响应。查询串 `note=A%26B` 经 Servlet 解码后成为 `A&B`。页面将同一个值用于两个位置。

| 位置 | 原始 HTML 中应看到 | 浏览器中的结果 |
| --- | --- | --- |
| 订单备注正文 | `备注=A&amp;B` | 显示 `备注=A&B`。 |
| “查看筛选参数”的链接 | 查询串部分为 `sku=PEN&amp;filter=A%26B` | 点击后访问本应用的 `/views/el`，得到 `query=PEN`、`filterEmpty=false`。 |

正文中的 `<c:out value="${param.note}" default="（未提供）"/>` 默认转义 XML 特殊字符，适合这里的 HTML 文本。直接写模板表达式 `${param.note}` 时 EL 只负责求值。省略 `note` 可复现默认文案，传 `?note=` 时值为空字符串，输出只剩 `备注=`。`default` 在求值结果为 `null` 时生效。[c:out 的属性](https://jakarta.ee/specifications/tags/3.0/tagdocs/c/out.html)

生成链接分两步。`c:url` 从当前应用上下文构造路径，嵌套的 `c:param` 按查询参数规则编码 `&` 为 `%26`。随后 `c:out` 把完整 URL 写入带引号的 `href`，将参数之间的分隔符 `&` 转成 HTML 实体 `&amp;`。如果运行时做了会话 URL 重写，路径部分可能带 `;jsessionid=…`，观察查询串即可。[c:url 与 c:param](https://jakarta.ee/specifications/tags/3.0/tagdocs/c/tld-summary.html)

## 实验三　让调用方决定面板正文

订单页上的“订单明细”和“订单备注”使用同一个 `panel.tag`。页面通过 `tagdir` 导入应用的 `/WEB-INF/tags/views` 目录，`panel.tag` 的文件名决定了 `order:panel` 中的本地标签名。使用方只需传标题和正文。

```jsp
<%@ taglib prefix="order" tagdir="/WEB-INF/tags/views" %>
<order:panel title="订单备注">
    <p>备注=<c:out value="${param.note}" default="（未提供）"/></p>
</order:panel>
```

标签文件用 `attribute` 指令声明必填的 `String title`，在 `<h2>` 中输出它。`<jsp:doBody/>` 在指定位置调用调用方给出的正文，`body-content="scriptless"` 允许正文使用模板文本、EL 和标签。查看实验一的任意响应，都能找到两个 `<section>`，各自有独立的标题和正文。切到空订单时，只有明细面板的正文随之改变。[Pages 3.1 §8.4.3 应用内标签文件](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#packaging-directly-in-a-web-application) · [§5.13 jsp:doBody](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#jspdobody)

**遮住结果自测。** 请求 `/views/tags?empty=yes&note=A%26B` 时，行数、备注、标题分别是什么？可以预期 0 行、正文显示 `A&B`、两个标题仍在。空列表分支只控制明细区域，两个面板都由外层 JSP 无条件调用。
