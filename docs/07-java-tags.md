# 07 · 把 Java 格式化逻辑接入 JSP

批处理监控页拿到的耗时是秒数，页面要显示“分:秒”。125 秒应显示 `2:05`，7 秒应显示 `0:07`。本章把同一个 Java 方法接到 JSP 的两个入口，观察一次是由标签写入响应，一次是由 EL 取得返回值。[完整页面](../src/main/webapp/tags/elapsed.jspx) · [Java 实现](../src/main/java/study/jsp/tags/ElapsedTag.java) · [标签库描述符](../src/main/webapp/WEB-INF/jobs.tld)

## 用一次请求对照两种调用

按 [README](../README.md) 启动应用，在第二个终端运行下列命令。Windows PowerShell 5.1 中使用 `curl.exe`。

```sh
curl -sS http://localhost:8080/jsp-review/tags/elapsed.jspx
curl -sS "http://localhost:8080/jsp-review/tags/elapsed.jspx?sample=short"
```

| 输入 | 第一行 | 第二行 |
| --- | --- | --- |
| 默认的 125 秒 | `handler=2:05` | `function=2:05` |
| `sample=short` 选择 7 秒 | `handler=0:07` | `function=0:07` |

**跟踪第一行。** `<job:elapsed seconds="${seconds}"/>` 是自定义动作。容器从 TLD 的 `tag-class` 找到 `ElapsedTag`，为这次 Simple Tag 调用创建实例，把属性按 `long` 求值并交给 `setSeconds`，然后调用 `doTag()`。处理器经 `getJspContext().getOut()` 写入当前页面输出。TLD 里的 `required`、`rtexprvalue` 和 `body-content` 分别约定必填属性、允许请求时表达式和空标签体。[Pages 3.1 §7.1.5、§7.3](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1.html)

**跟踪第二行。** TLD 的 `function-signature` 将 `job:format` 映射到 `public static String format(long)`。`${job:format(seconds)}` 求值后返回字符串，本例把它放入 `jsp:text`。同一个函数结果也可以作为另一个标签的属性值。格式化方法拿到的只有数值参数，因此两行会得到相同结果。[Pages 3.1 §2.11](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1.html)

## 从页面前缀找到 Java 类

1. 打开 `elapsed.jspx`，找到 `xmlns:job="urn:study:jobs"`。这份页面是采用 XML 语法的 JSP 文档，`xmlns` 绑定标签库，`jsp:directive.page` 设置响应类型，`jsp:text` 明确输出文本。运行上一条命令时加上 `-i`，可以看到 `Content-Type: text/plain;charset=UTF-8`。
2. 在 `WEB-INF/jobs.tld` 找到同一个 `uri`。沿着 `tag-class` 和 `function-class` 定位到 Java 方法。解析发生在应用内，`urn:study:jobs` 是标识符。
3. 回到[第 4 章的面板](04-tags.md)。那里的 `.tag` 适合用模板描述可复用的 HTML 结构。本章的标签处理器让 Java 代码访问页面输出，EL 函数则把 Java 的计算结果交给表达式使用。[Pages 3.1 §6.3、§7.3、§8.4](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1.html)

**自测。** 想把耗时写入另一个标签的 `value` 属性，应选哪种调用？把 `${job:format(seconds)}` 作为属性表达式传入即可。`doTag()` 的返回类型是 `void`，本例中它的效果已经体现在响应正文里。

[上一章 · 错误处理](06-errors.md) · [下一章 · 部署与排查](08-deployment.md)
