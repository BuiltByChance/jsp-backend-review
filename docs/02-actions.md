# 02 · 页面复用、请求分派与 JavaBean

订单页既要复用片段，又要把请求交给收据页。先看编译结果。片段和调用页会编译成几个类？执行完目标后，调用页还会继续输出吗？用同一个订单编号 `R-17`，可以在响应里看清这两条边界。

按 [README](../README.md) 启动应用后，在另一个终端执行以下命令。Windows PowerShell 用户使用 `curl.exe`。

## 同一次请求里的两种 include

```sh
curl -s "http://localhost:8080/jsp-review/mechanics/include.jsp?channel=caller"
```

先读输出，再对照三份源码。[调用页](../src/main/webapp/mechanics/include.jsp) · [翻译期片段](../src/main/webapp/WEB-INF/mechanics/translation.jspf) · [请求期子页](../src/main/webapp/WEB-INF/mechanics/request-part.jsp)

```text
staticLocal=same-unit
staticPage=caller-page
dynamicPageEmpty=true
dynamicTicket=R-17
dynamicChannel=component
callerChannel=caller
callerPage=caller-page
```

| 观察点 | `<%@ include file="…" %>` | `<jsp:include page="…">` |
| --- | --- | --- |
| 何时处理 | 翻译时将文件内容纳入当前翻译单元 | 执行时由容器调用目标资源，将其输出插入当前响应 |
| 局部变量与 page 属性 | 片段在变量声明之后，可以使用 `translationLabel`，也能读到当前 page 的 `marker` | 目标 JSP 单独执行，有自己的 page 作用域。`dynamicPageEmpty=true` |
| 传递数据 | 沿用当前页面里的名字 | 能读取共同的 request 属性，也能通过 `jsp:param` 传入参数 |
| 返回调用页 | 翻译后就是页面的一部分 | 子页结束后继续输出，最后两行来自调用页 |

把 `channel=caller` 从 URL 中去掉，再执行一次。子页仍收到 `dynamicChannel=component`，调用页变成 `callerChannel=absent`。`jsp:param` 在本次 include 或 forward 期间补充请求参数。与原请求同名时，新值排在前面，所以子页取得 `component`。`ticket` 则是用 `requestScope` 取出的服务器端对象，它未出现在 URL 里。这两个通道分别对应 `getParameter` 和 `getAttribute`。[Pages 3.1 §1.10.3 include 指令](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#the-include-directive) · [§5.4–5.6 标准动作](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#jsp:include)

本例也串起三条常见指令。`page` 配置本页的编码、内容类型和会话参与方式，`include` 把源文件并入翻译单元，`taglib` 把 `c` 前缀绑定到 `jakarta.tags.core`。因此翻译器能识别 `c:set` 和 `c:out`。JSP 原生的 `jsp:include` 和 `jsp:param` 属于标准动作，可直接使用。[Pages 3.1 §1.10 指令](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#directives)

## forward 会清空什么，保留什么

```sh
curl -i http://localhost:8080/jsp-review/mechanics/forward.jsp
```

响应为 `200`，正文只有以下有效行。调用页在转发前已把 `caller-buffer-before-forward` 写到缓冲区，转发语句后面还留有 `caller-text-after-forward`。在响应尚未提交时，`jsp:forward` 清除已缓冲的正文并把控制权交给目标。转发成功后，调用页的后续内容不会执行。浏览器地址栏仍以 `/mechanics/forward.jsp` 结尾，因为整个流程只发生了一次客户端请求。[调用页](../src/main/webapp/mechanics/forward.jsp) · [收据页](../src/main/webapp/WEB-INF/mechanics/receipt.jsp) · [Pages 3.1 §5.5 转发](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#jsp:forward)

```text
target=receipt
ticket=R-17
channel=forward
```

`ticket` 仍能取到，说明 request 属性跨过了分派边界。`channel` 则由调用页用 `jsp:param` 提供。排查转发失败时，要沿代码检查输出缓冲是否已经刷新并提交响应。此时再次转发会抛出异常。[Pages 3.1 §5.5 转发前提](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#jsp:forward)

## JavaBean 的初始化为什么只执行一次

历史项目常通过标准动作在某个作用域中查找、创建并访问 JavaBean。打开同一页两次，每个新请求均应输出 `firstQuantity=3` 和 `reusedQuantity=3`。[订单行 JavaBean](../src/main/java/study/jsp/mechanics/OrderLine.java) · [创建页](../src/main/webapp/mechanics/bean.jsp) · [再次查找的子页](../src/main/webapp/WEB-INF/mechanics/bean-read.jsp)

```sh
curl -s http://localhost:8080/jsp-review/mechanics/bean.jsp
curl -s http://localhost:8080/jsp-review/mechanics/bean.jsp
```

1. 主页面执行 `<jsp:useBean id="line" scope="request" class="study.jsp.mechanics.OrderLine">`。当前 request 里没有 `line`，于是用公开无参构造器创建对象，绑定属性，再执行标签体。
2. 标签体内的 `<jsp:setProperty name="line" property="quantity" value="3"/>` 根据 JavaBean 属性类型把字面量转换为 `int` 并调用 `setQuantity`。`jsp:getProperty` 调用 `getQuantity`，写出 `3`。
3. 子页再次按 `request` 和同一个 `id` 查找，取到原对象，跳过整个 `useBean` 标签体。子页源码中写着 `value="99"`，却读到 `3`。新发起一次 HTTP 请求会有新的 request 作用域，流程从第一步开始。[Pages 3.1 §5.1–5.3 Bean 标准动作](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#jsp:useBean)

**改一处再预测。** 把子页 `bean-read.jsp` 的 `scope="request"` 改成 `scope="page"`，保存后重新打包并启动，再请求 `bean.jsp`。预期两行分别是 `firstQuantity=3`、`reusedQuantity=99`。因为子页在自己的 page 作用域查找，所以创建了第二个 Bean。完成后还原该属性，再运行仓库校验。

**合上源码自测。** 静态片段为什么能读取 Java 局部变量？运行期 include 如何给子页提供一次性的 `channel`？转发前写入、尚未提交的文本为什么没有出现在收据里？三个答案分别对应翻译单元、请求参数的有效期和响应缓冲。

[返回上一章 · JSP 运行机制](01-runtime.md) · [返回学习路线](../README.md)
