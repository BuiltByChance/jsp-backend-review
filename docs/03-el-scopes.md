# 03 · 作用域与 EL 中的取值顺序

调试订单详情页时，先给空值归类。请求参数来自 HTTP，属性由服务器写入，JavaBean 属性则来自对象的 getter。它们可以拼写相同，读取入口和生命周期各自独立。本章的两个实验分别回答“同名属性选谁”和“找到对象后如何继续取值”。

先按 [README 的运行说明](../README.md) 启动项目。下面的 `curl` 命令适用于常见终端，在 Windows PowerShell 5.1 中请用 `curl.exe`。只想浏览页面也可以把双引号中的 URL 复制到浏览器。

## 实验一　让同一个名字出现在四层作用域

Servlet 在初始化时写入应用属性，在本次请求上写入请求属性，收到 `remember=yes` 时还向会话写入同名属性。JSP 用 `<c:set var="viewTier" value="PAGE" scope="page"/>` 再添一层，最后用 `jsp:include` 调用另一个 JSP。源码见 [Servlet](../src/main/java/study/jsp/views/ViewLabServlet.java)、[主页面](../src/main/webapp/WEB-INF/views-lab/scope.jsp) 和 [被包含页](../src/main/webapp/WEB-INF/views-lab/included-scope.jsp)。

```sh
curl -sS -c jsp-study.cookies "http://localhost:8080/jsp-review/views/scope?remember=yes"
curl -sS -b jsp-study.cookies "http://localhost:8080/jsp-review/views/scope?skipRequest=yes"
curl -sS "http://localhost:8080/jsp-review/views/scope?skipRequest=yes"
```

| 请求 | 主页面 `lookup` | 被包含页 `included` | 如何解释 |
| --- | --- | --- | --- |
| 第一次，保存会话 cookie | `PAGE` | `REQUEST` | 主页面逐项输出 `page=PAGE`、`request=REQUEST`、`session=SESSION`、`application=APPLICATION`。被包含页有自己的 page 作用域，仍能读到同一请求。 |
| 第二次，带回 cookie，跳过请求属性 | `PAGE` | `SESSION` | 本次请求显示 `request=(unset)`，上次写入的会话属性仍在。 |
| 第三次，使用全新客户端，跳过请求属性 | `PAGE` | `APPLICATION` | 新会话显示 `session=(unset)`。两个客户端读到同一应用中的共享配置。 |

对于这个普通属性名，`${viewTier}` 依次查找 **page → request → session → application**，命中即停止。`${requestScope.viewTier}` 直接查请求层，适合控制器与视图约定好的模型名。page 属性适合一次页面求值中的临时值，request 属性适合同一请求的转发或包含，session 属性随会话跨请求保留，application 属性保留在当前 Web 应用的 ServletContext 中。示例在应用层只存不可变字符串。订单、登录用户等每个访问者不同的数据应有自己的作用域。[Pages 3.1 §1.8.2 与 §1.8.4](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#objects-and-scopes)

## 实验二　从参数、列表、映射和 JavaBean 取值

```sh
curl -sS "http://localhost:8080/jsp-review/views/el?sku=WEB&sku=APP"
curl -sS "http://localhost:8080/jsp-review/views/el?filter=%20"
```

控制器同时执行 `request.setAttribute("sku", "MODEL-PEN")`，还放入一个订单行列表和一个规则映射。逐行对照第一条请求的 HTML。源码见 [控制器](../src/main/java/study/jsp/views/ViewLabServlet.java)、[订单行的 getter](../src/main/java/study/jsp/views/OrderLine.java) 和 [EL 页面](../src/main/webapp/WEB-INF/views-lab/el.jsp)。

| 表达式 | 第一次请求的结果 | 求值过程 |
| --- | --- | --- |
| `${pageContext.request.method}` | `method=GET` | 从 EL 隐式对象 `pageContext` 调用 `getRequest()`，再取 `getMethod()`。 |
| `${param.sku}`、`${paramValues.sku}` | `query=WEB`、`all=WEB,APP` | `param` 给出第一个值，`paramValues` 给出同名参数的字符串数组。页面循环输出数组元素。 |
| `${requestScope.sku}` | `model=MODEL-PEN` | 精确读取 `setAttribute` 写入的对象。修改 URL 中的 `sku` 只影响上一行。 |
| `${lines[0].sku}` | `firstSku=PEN` | 先找到请求中的列表，按从 0 开始的下标取第一行，再调用 `getSku()`。 |
| `${lines[1]['quantity']}` | `secondQty=1` | 第二行的 JavaBean 属性由 `getQuantity()` 提供。固定属性名也能用方括号。 |
| `${rules['min-qty']}`、`${rules['min-qty'] + 1}` | `minQty=3`、`nextQty=4` | 带连字符的 Map 键放在引号内。控制器存入字符串 `"3"`，算术加法促使 EL 转换为数字。 |
| `${empty lines}`、`${empty param.filter}` | `linesEmpty=false`、`filterEmpty=true` | 列表中有两行，查询串里没有 `filter`。 |

第二条请求中 `query=(unset)`，而 `filterEmpty=false`。`%20` 解码后是一个空格，有一个字符。把它改为 `?filter=`，结果又是 `true`。`empty` 对 `null`、空字符串、空数组、空集合和空映射为真。EL 的下标、属性读取和运算符有各自的转换规则，排查差异时应先看模型中的实际类型。[EL 5.0 §1.5–1.7](https://jakarta.ee/specifications/expression-language/5.0/jakarta-expression-language-spec-5.0#resolution-of-model-objects-and-their-properties-or-methods) · [§1.11 empty](https://jakarta.ee/specifications/expression-language/5.0/jakarta-expression-language-spec-5.0#empty-operator-empty-a)

### Java 脚本里的 request，换成 EL 怎么写

| Java 脚本环境 | 同一实验里的 EL 取法 | 适用场景 |
| --- | --- | --- |
| `request.getParameter("sku")` | `${param.sku}` | 读客户端输入 |
| `request.getAttribute("sku")` | `${requestScope.sku}` | 读服务器模型 |
| `request.getMethod()` | `${pageContext.request.method}` | 读请求对象本身的属性 |

`request` 是 JSP 脚本隐式对象名。EL 另有自己的隐式对象表，包含 `pageContext`、四个作用域映射及 `param` 等。写成 `${request.method}` 时，第一个名字会参与 EL 的名称解析。用实验中的 `pageContext.request` 能明确选中 Servlet 请求对象。[Pages 3.1 §1.8.3](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#implicit-objects) · [§2.4 EL 隐式对象](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#_Implicit_Objects)

**遮住结果自测。** 第二条作用域请求如果保留 cookie、去掉 `skipRequest=yes`，被包含页会输出什么？访问 `/views/scope` 时控制器重新写入 request 属性，所以答案是 `included=REQUEST`。同一会话的 `session=SESSION` 仍然可见。
