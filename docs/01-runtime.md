# 01 · 一次 JSP 请求如何变成响应

接手一个老项目时，看到页面里的 Java 变量，先判断它在生成类里的位置。方法局部变量属于一次调用，实例字段可能被多个请求线程访问。这个判断也解释了为什么同一个 JSP 上的两行代码，生命周期可以完全不同。

在仓库根目录按 [README 的启动步骤](../README.md) 启动应用。下面的命令使用 curl，Windows PowerShell 用户请将命令名写成 `curl.exe`。

## 从页面追到生成的 Servlet

以下页面用一条中文模板文本、一个实例字段和一个局部变量标出三个观察点。`jspInit()` 给 `phase` 赋值，`_jspService(request, response)` 在每次请求时执行页面主体，`jspDestroy()` 在实例退出服务时记录日志。Jasper 可以在首次访问时翻译、编译并加载页面，也可以使用预编译结果。初始化次数应按**页面实例**理解，重新部署可能产生新实例。[实验源码](../src/main/webapp/mechanics/lifecycle.jsp) · [Pages 3.1 §1.1.4](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#translation-and-execution-phases) · [§11.2 页面实现类](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#jsp-page-implementation-class)

```sh
curl -i http://localhost:8080/jsp-review/mechanics/lifecycle.jsp
curl -s http://localhost:8080/jsp-review/mechanics/lifecycle.jsp
```

两次正文都应有以下三行，页面中指令周围的空行可以忽略。

```text
lesson=生命周期
phase=ready
localVisits=1
```

到仓库根目录查找 Jasper 保存在当前 Tomcat 工作目录里的 Java 源码。先请求一次页面再查找。PowerShell 可运行下面两行。

```powershell
$jspSource = Get-ChildItem target/tomcat-base/work -Recurse -Filter lifecycle_jsp.java
Select-String -Path $jspSource.FullName -Pattern 'String phase|jspInit\(|_jspService\(|int localVisits|jspDestroy\('
```

在 Linux 或 macOS 上使用同一组关键字。

```sh
find target/tomcat-base/work -name lifecycle_jsp.java -exec grep -nE 'String phase|jspInit\(|_jspService\(|int localVisits|jspDestroy\(' {} \;
```

`phase` 出现在方法体外，`localVisits` 出现在 `_jspService` 里面。每次请求都会重新创建后者，所以刷新后仍是 `1`。如果把一次请求的订单或用户存在页面实例字段里，并发请求就可能读到别人的数据。本例只在容器初始化时写入共享的 `phase`，请求处理时只读。启动后观察容器日志可找到 `mechanics/lifecycle initialized`，正常停止应用时可找到 `mechanics/lifecycle destroyed`。`keepgenerated` 和 `scratchdir` 控制 Jasper 是否保留源码及其位置。[Tomcat 10.1 Jasper 配置](https://tomcat.apache.org/tomcat-10.1-doc/jasper-howto.html#Configuration)

## 读懂旧页面的三种 Java 语法

在上一个实验的 JSP 和生成的 Java 文件之间对照下表。方法体中的代码按页面出现的顺序参与渲染。[Pages 3.1 §1.12 脚本元素](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#scripting-elements)

| 页面写法 | 生成位置或效果 | 本例如何核对 |
| --- | --- | --- |
| `<%! … %>` 声明 | 页面实现类的成员 | 查找字段 `phase` 和两个生命周期方法 |
| `<% … %>` 脚本段 | 请求处理方法中的 Java 语句 | 查找 `int localVisits = 0` 及自增语句 |
| `<%= … %>` 表达式 | 计算 Java 表达式，向当前 `out` 写出结果 | 用 curl 看到 `phase=ready` 与 `localVisits=1` |

## 用响应头区分源码编码和输出编码

上面的 `curl -i` 同时给出 HTTP 响应头和正文。检查 `Content-Type` 中的 `text/plain` 和 `charset=UTF-8`，再检查正文 `lesson=生命周期`。`pageEncoding="UTF-8"` 告诉翻译器如何读取该 JSP 文件，`contentType="text/plain; charset=UTF-8"` 指定本响应的媒体类型与字符编码。若请求参数出现乱码，还要单独检查**请求**的解码时机与配置。修改 JSP 的文件编码会影响模板字面量，而表单参数属于另一条数据路径。[Pages 3.1 §4.1–4.3 字符编码](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#page-character-encoding)

## 用一次 GET 定位八个脚本隐式对象

```sh
curl -s http://localhost:8080/jsp-review/mechanics/objects.jsp
```

下面每一行都能与 JSP 源码中的一次调用对应。普通 JSP 默认参与会话，`session="false"` 的页面不能在脚本中引用隐式变量 `session`。这些名字属于 JSP **脚本环境**。在 EL 中取请求方法可以写 `${pageContext.request.method}`。[实验源码](../src/main/webapp/mechanics/objects.jsp) · [Pages 3.1 §1.8.3 脚本隐式对象](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#implicit-objects) · [§2.4 EL 隐式对象](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#_Implicit_Objects)

| 对象 | 当前请求的观测值 | 含义 |
| --- | --- | --- |
| `request`、`response` | `method=GET`、`encoding=UTF-8` | HTTP 请求与响应 |
| `pageContext` | `pageAttribute=page-only` | 默认把属性存入本次页面执行的 page 作用域 |
| `session` | `sessionAttached=true` | 与当前请求关联的 HTTP 会话 |
| `config`、`application` | `configOwnsApplication=true` | 当前 Servlet 的配置可取得同一 Web 应用的 `ServletContext` |
| `page` | `pageIsThis=true` | 当前执行的页面实现类实例 |
| `out` | `writer=JspWriter` | 写入当前 JSP 的字符输出流 |

第九个隐式对象 `exception` 出现在 `isErrorPage="true"` 的错误页。先访问正常路径，再用开关触发一个固定异常。调用页通过 `errorPage` 指定处理页，后者只输出是否取得异常，便于观察错误响应。[调用页](../src/main/webapp/mechanics/error-demo.jsp) · [错误页](../src/main/webapp/WEB-INF/mechanics/error.jsp) · [Pages 3.1 §1.4.3](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#using-jsps-as-error-pages)

```sh
curl -i http://localhost:8080/jsp-review/mechanics/error-demo.jsp
curl -i "http://localhost:8080/jsp-review/mechanics/error-demo.jsp?fail=on"
```

第一个响应为 `200` 和 `result=ok`。第二个响应为 `500`，正文包含 `result=handled` 与 `hasException=true`。这里的错误发生在执行阶段。若 Jasper 连 Servlet 类都无法生成，例如旧页面的脚本有 Java 语法错误，应从容器编译诊断及 JSP 行号着手。[Pages 3.1 §1.4 错误处理](https://jakarta.ee/specifications/pages/3.1/jakarta-server-pages-spec-3.1#error-handling)

**合上源码自测。** 两个请求同时进入 `lifecycle.jsp`，哪些变量可以各自从零计数？为什么 `objects.jsp` 可以通过 `pageContext` 读取本页属性？在错误页观察到 `500` 时，哪一行输出能说明它拿到了异常对象？

[下一章 · 指令、标准动作与请求分派](02-actions.md)
